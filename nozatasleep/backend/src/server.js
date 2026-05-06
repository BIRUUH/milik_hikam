require('dotenv').config();
require('express-async-errors');

const cors = require('cors');
const express = require('express');
const { db, ensureUserSettings, initDatabase, closeDatabase } = require('./db');
const {
  authMiddleware,
  createAuthToken,
  hashPassword,
  sanitizeUser,
  verifyPassword,
} = require('./auth');

const app = express();

app.use(cors());
app.use(express.json({ limit: '2mb' }));

const requireAuth = authMiddleware(db);

function nowIso() {
  return new Date().toISOString();
}

function toIsoString(value) {
  if (!value) {
    return value;
  }
  if (value instanceof Date) {
    return value.toISOString();
  }
  if (typeof value === 'string' && value.includes(' ')) {
    return `${value.replace(' ', 'T')}Z`;
  }
  return value;
}

function clamp(value, min, max) {
  return Math.min(Math.max(value, min), max);
}

function normalizeEmail(value) {
  return String(value || '')
    .trim()
    .toLowerCase();
}

function parsePositiveInt(value) {
  const parsed = Number(value);
  if (!Number.isInteger(parsed) || parsed <= 0) {
    return null;
  }
  return parsed;
}

function parseIsoDate(value) {
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) {
    return null;
  }
  return date;
}

function isValidEmail(value) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value);
}

function isValidTime(value) {
  return /^([01]\d|2[0-3]):([0-5]\d)$/.test(value);
}

function normalizeLevel(value) {
  if (value === undefined || value === null) {
    return null;
  }
  const numeric = Number(value);
  if (!Number.isFinite(numeric)) {
    return null;
  }
  if (numeric >= 0 && numeric <= 1) {
    return Number(numeric.toFixed(4));
  }
  if (numeric > 1 && numeric <= 100) {
    return Number((numeric / 100).toFixed(4));
  }
  return null;
}

function mapSettings(row) {
  return {
    notificationsEnabled: Boolean(row.notifications_enabled),
    theme: row.theme,
    alarmVolume: row.alarm_volume,
    preferredBedtime: row.preferred_bedtime,
    wakeWindowStart: row.wake_window_start,
    wakeWindowEnd: row.wake_window_end,
    targetSleepHours: row.target_sleep_hours,
    updatedAt: toIsoString(row.updated_at),
  };
}

async function getSettings(userId) {
  await ensureUserSettings(userId);
  const row = await db
    .prepare(
      `
        SELECT
          notifications_enabled,
          theme,
          alarm_volume,
          preferred_bedtime,
          wake_window_start,
          wake_window_end,
          target_sleep_hours,
          updated_at
        FROM settings
        WHERE user_id = ?
      `,
    )
    .get(userId);
  return mapSettings(row);
}

function mapSleepSession(row) {
  return {
    id: row.id,
    userId: row.user_id,
    soundscapeId: row.soundscape_id,
    soundscapeName: row.soundscape_name || null,
    startedAt: toIsoString(row.started_at),
    endedAt: toIsoString(row.ended_at),
    durationMinutes: row.duration_minutes,
    qualityScore: row.quality_score,
    qualityLabel: row.quality_label,
    status: row.status,
    wokeUpByAlarm: Boolean(row.woke_up_by_alarm),
    createdAt: toIsoString(row.created_at),
    updatedAt: toIsoString(row.updated_at),
  };
}

function mapNote(row) {
  return {
    id: row.id,
    userId: row.user_id,
    sleepSessionId: row.sleep_session_id,
    title: row.title,
    dreamText: row.dream_text,
    mood: row.mood,
    voiceNoteUrl: row.voice_note_url,
    wokeUpAt: toIsoString(row.woke_up_at),
    createdAt: toIsoString(row.created_at),
    updatedAt: toIsoString(row.updated_at),
  };
}

function qualityLabel(score) {
  if (score >= 85) {
    return 'Excellent';
  }
  if (score >= 70) {
    return 'Good';
  }
  if (score >= 55) {
    return 'Fair';
  }
  return 'Poor';
}

function calculateSleepQuality({
  durationMinutes,
  targetSleepHours,
  avgMovement,
  avgNoise,
}) {
  const hours = durationMinutes / 60;
  const durationPenalty = clamp(Math.abs(targetSleepHours - hours) * 10, 0, 40);
  const movementPenalty = clamp((avgMovement || 0) * 25, 0, 25);
  const noisePenalty = clamp((avgNoise || 0) * 20, 0, 20);

  const score = Math.round(
    clamp(100 - durationPenalty - movementPenalty - noisePenalty, 10, 100),
  );

  return {
    score,
    label: qualityLabel(score),
    factors: {
      durationPenalty: Number(durationPenalty.toFixed(2)),
      movementPenalty: Number(movementPenalty.toFixed(2)),
      noisePenalty: Number(noisePenalty.toFixed(2)),
    },
  };
}

async function findPreferredSoundscape(userId, avgQualityScore) {
  const favorite = await db
    .prepare(
      `
        SELECT
          sc.id,
          sc.name,
          sc.category,
          sc.file_url
        FROM user_soundscape_preferences pref
        JOIN soundscapes sc ON sc.id = pref.soundscape_id
        WHERE pref.user_id = ? AND pref.is_favorite = 1
        ORDER BY pref.use_count DESC, pref.updated_at DESC
        LIMIT 1
      `,
    )
    .get(userId);

  if (favorite) {
    return {
      ...favorite,
      reason: 'Favorite soundscape kamu diprioritaskan untuk malam ini.',
    };
  }

  const candidates =
    avgQualityScore < 60
      ? ['Rain Sound', 'Gentle Breeze']
      : avgQualityScore < 80
        ? ['Ocean Waves', 'Mountain Sound']
        : ['Waterfall', 'Mountain Sound'];

  for (const name of candidates) {
    const row = await db
      .prepare(
        `
          SELECT id, name, category, file_url
          FROM soundscapes
          WHERE name = ?
          LIMIT 1
        `,
      )
      .get(name);

    if (row) {
      return {
        ...row,
        reason:
          avgQualityScore < 60
            ? 'Kualitas tidur menurun, gunakan audio yang lebih stabil untuk membantu relaksasi.'
            : avgQualityScore < 80
              ? 'Kualitas tidur cukup, soundscape netral direkomendasikan.'
              : 'Kualitas tidur bagus, pertahankan pola dengan soundscape favorit alami.',
      };
    }
  }

  const fallback = await db
    .prepare(
      `
        SELECT id, name, category, file_url
        FROM soundscapes
        ORDER BY id ASC
        LIMIT 1
      `,
    )
    .get();

  if (!fallback) {
    return null;
  }

  return {
    ...fallback,
    reason: 'Gunakan soundscape default.',
  };
}

async function getSessionForUser(sessionId, userId) {
  return db
    .prepare(
      `
        SELECT
          s.*,
          sc.name AS soundscape_name
        FROM sleep_sessions s
        LEFT JOIN soundscapes sc ON sc.id = s.soundscape_id
        WHERE s.id = ? AND s.user_id = ?
        LIMIT 1
      `,
    )
    .get(sessionId, userId);
}

app.get('/health', (_req, res) => {
  res.json({
    status: 'ok',
    service: 'nozatasleep-backend',
    now: nowIso(),
  });
});

app.post('/api/auth/signup', async (req, res) => {
  const name = String(req.body?.name || '').trim();
  const usernameRaw = req.body?.username;
  const email = normalizeEmail(req.body?.email);
  const password = String(req.body?.password || '');

  if (name.length < 2 || name.length > 80) {
    return res
      .status(400)
      .json({ error: 'Name wajib 2-80 karakter.' });
  }

  if (!isValidEmail(email)) {
    return res.status(400).json({ error: 'Format email tidak valid.' });
  }

  if (password.length < 8) {
    return res
      .status(400)
      .json({ error: 'Password minimal 8 karakter.' });
  }

  const username =
    usernameRaw === undefined || usernameRaw === null
      ? null
      : String(usernameRaw).trim();

  if (username && (username.length < 3 || username.length > 30)) {
    return res
      .status(400)
      .json({ error: 'Username wajib 3-30 karakter.' });
  }

  const existingEmail = await db
    .prepare(`SELECT id FROM users WHERE email = ? LIMIT 1`)
    .get(email);
  if (existingEmail) {
    return res.status(409).json({ error: 'Email sudah terdaftar.' });
  }

  if (username) {
    const existingUsername = await db
    .prepare(`SELECT id FROM users WHERE username = ? LIMIT 1`)
      .get(username);
    if (existingUsername) {
      return res.status(409).json({ error: 'Username sudah dipakai.' });
    }
  }

  const createdAt = nowIso();
  const inserted = await db
    .prepare(
      `
        INSERT INTO users (
          name, username, email, password_hash, avatar_url, created_at, updated_at
        ) VALUES (?, ?, ?, ?, NULL, ?, ?)
      `,
    )
    .run(name, username || null, email, hashPassword(password), createdAt, createdAt);

  const userId = Number(inserted.lastInsertRowid);
  await ensureUserSettings(userId);

  const token = await createAuthToken(db, userId);
  const userRow = await db
    .prepare(
      `
        SELECT id, name, username, email, avatar_url, created_at, updated_at
        FROM users
        WHERE id = ?
      `,
    )
    .get(userId);

  return res.status(201).json({
    user: sanitizeUser(userRow),
    token: token.token,
    expiresAt: token.expiresAt,
  });
});

app.post('/api/auth/signin', async (req, res) => {
  const email = normalizeEmail(req.body?.email);
  const password = String(req.body?.password || '');

  if (!email || !password) {
    return res.status(400).json({ error: 'Email dan password wajib diisi.' });
  }

  const userRow = await db
    .prepare(
      `
        SELECT *
        FROM users
        WHERE email = ? AND deleted_at IS NULL
        LIMIT 1
      `,
    )
    .get(email);

  if (!userRow || !verifyPassword(password, userRow.password_hash)) {
    return res.status(401).json({ error: 'Email atau password salah.' });
  }

  await ensureUserSettings(userRow.id);
  const token = await createAuthToken(db, userRow.id);

  return res.json({
    user: sanitizeUser(userRow),
    token: token.token,
    expiresAt: token.expiresAt,
  });
});

app.post('/api/auth/logout', requireAuth, async (req, res) => {
  await db.prepare(
    `
      UPDATE auth_tokens
      SET revoked_at = ?
      WHERE token = ?
    `,
  ).run(nowIso(), req.authToken);

  return res.json({ success: true });
});

app.get('/api/auth/me', requireAuth, async (req, res) => {
  return res.json({
    user: req.user,
    settings: await getSettings(req.user.id),
  });
});

app.get('/api/profile', requireAuth, async (req, res) => {
  return res.json({
    user: req.user,
    settings: await getSettings(req.user.id),
  });
});

app.patch('/api/profile', requireAuth, async (req, res) => {
  const updates = [];
  const values = [];

  if (req.body?.name !== undefined) {
    const name = String(req.body.name).trim();
    if (name.length < 2 || name.length > 80) {
      return res
        .status(400)
        .json({ error: 'Name wajib 2-80 karakter.' });
    }
    updates.push('name = ?');
    values.push(name);
  }

  if (req.body?.avatarUrl !== undefined) {
    const avatarUrl = String(req.body.avatarUrl || '').trim();
    updates.push('avatar_url = ?');
    values.push(avatarUrl || null);
  }

  if (req.body?.username !== undefined) {
    const username = String(req.body.username || '').trim();
    if (!username || username.length < 3 || username.length > 30) {
      return res
        .status(400)
        .json({ error: 'Username wajib 3-30 karakter.' });
    }

    const existing = await db
    .prepare(
        `
          SELECT id
          FROM users
          WHERE username = ? AND id <> ?
          LIMIT 1
        `,
      )
      .get(username, req.user.id);

    if (existing) {
      return res.status(409).json({ error: 'Username sudah dipakai.' });
    }

    updates.push('username = ?');
    values.push(username);
  }

  if (updates.length === 0) {
    return res.status(400).json({ error: 'Tidak ada perubahan data.' });
  }

  updates.push('updated_at = ?');
  values.push(nowIso());
  values.push(req.user.id);

  await db.prepare(
    `
      UPDATE users
      SET ${updates.join(', ')}
      WHERE id = ? AND deleted_at IS NULL
    `,
  ).run(...values);

  const userRow = await db
    .prepare(
      `
        SELECT id, name, username, email, avatar_url, created_at, updated_at
        FROM users
        WHERE id = ?
      `,
    )
    .get(req.user.id);

  return res.json({ user: sanitizeUser(userRow) });
});

app.patch('/api/profile/username', requireAuth, async (req, res) => {
  const username = String(req.body?.username || '').trim();
  if (!username || username.length < 3 || username.length > 30) {
    return res.status(400).json({ error: 'Username wajib 3-30 karakter.' });
  }

  const existing = await db
    .prepare(
      `
        SELECT id
        FROM users
        WHERE username = ? AND id <> ?
        LIMIT 1
      `,
    )
    .get(username, req.user.id);
  if (existing) {
    return res.status(409).json({ error: 'Username sudah dipakai.' });
  }

  await db.prepare(
    `
      UPDATE users
      SET username = ?, updated_at = ?
      WHERE id = ?
    `,
  ).run(username, nowIso(), req.user.id);

  return res.json({ success: true, username });
});

app.delete('/api/profile', requireAuth, async (req, res) => {
  const deletedAt = nowIso();
  await db.prepare(
    `
      UPDATE users
      SET deleted_at = ?, updated_at = ?
      WHERE id = ?
    `,
  ).run(deletedAt, deletedAt, req.user.id);

  await db.prepare(
    `
      UPDATE auth_tokens
      SET revoked_at = ?
      WHERE user_id = ? AND revoked_at IS NULL
    `,
  ).run(deletedAt, req.user.id);

  return res.json({ success: true });
});

app.get('/api/settings', requireAuth, async (req, res) => {
  return res.json({ settings: await getSettings(req.user.id) });
});

app.patch('/api/settings', requireAuth, async (req, res) => {
  const updates = [];
  const values = [];

  if (req.body?.notificationsEnabled !== undefined) {
    updates.push('notifications_enabled = ?');
    values.push(req.body.notificationsEnabled ? 1 : 0);
  }

  if (req.body?.theme !== undefined) {
    const theme = String(req.body.theme || '').trim().toLowerCase();
    if (!theme) {
      return res.status(400).json({ error: 'Theme tidak boleh kosong.' });
    }
    updates.push('theme = ?');
    values.push(theme);
  }

  if (req.body?.alarmVolume !== undefined) {
    const volume = Number(req.body.alarmVolume);
    if (!Number.isFinite(volume) || volume < 0 || volume > 1) {
      return res
        .status(400)
        .json({ error: 'alarmVolume wajib antara 0.0 - 1.0.' });
    }
    updates.push('alarm_volume = ?');
    values.push(Number(volume.toFixed(2)));
  }

  if (req.body?.preferredBedtime !== undefined) {
    const bedtime = String(req.body.preferredBedtime || '').trim();
    if (!isValidTime(bedtime)) {
      return res.status(400).json({ error: 'Format preferredBedtime HH:mm.' });
    }
    updates.push('preferred_bedtime = ?');
    values.push(bedtime);
  }

  if (req.body?.wakeWindowStart !== undefined) {
    const wakeWindowStart = String(req.body.wakeWindowStart || '').trim();
    if (!isValidTime(wakeWindowStart)) {
      return res.status(400).json({ error: 'Format wakeWindowStart HH:mm.' });
    }
    updates.push('wake_window_start = ?');
    values.push(wakeWindowStart);
  }

  if (req.body?.wakeWindowEnd !== undefined) {
    const wakeWindowEnd = String(req.body.wakeWindowEnd || '').trim();
    if (!isValidTime(wakeWindowEnd)) {
      return res.status(400).json({ error: 'Format wakeWindowEnd HH:mm.' });
    }
    updates.push('wake_window_end = ?');
    values.push(wakeWindowEnd);
  }

  if (req.body?.targetSleepHours !== undefined) {
    const targetSleepHours = Number(req.body.targetSleepHours);
    if (
      !Number.isFinite(targetSleepHours) ||
      targetSleepHours < 4 ||
      targetSleepHours > 12
    ) {
      return res
        .status(400)
        .json({ error: 'targetSleepHours wajib antara 4 - 12 jam.' });
    }
    updates.push('target_sleep_hours = ?');
    values.push(Number(targetSleepHours.toFixed(1)));
  }

  if (updates.length === 0) {
    return res.status(400).json({ error: 'Tidak ada perubahan setting.' });
  }

  updates.push('updated_at = ?');
  values.push(nowIso());
  values.push(req.user.id);

  await db.prepare(
    `
      UPDATE settings
      SET ${updates.join(', ')}
      WHERE user_id = ?
    `,
  ).run(...values);

  return res.json({ settings: await getSettings(req.user.id) });
});

app.get('/api/soundscapes', async (req, res) => {
  const category = String(req.query?.category || '').trim().toLowerCase();
  const keyword = String(req.query?.q || '').trim();

  let rows;
  if (category && keyword) {
    rows = await db
    .prepare(
        `
          SELECT id, name, category, duration_seconds, file_url
          FROM soundscapes
          WHERE category = ? AND name LIKE ?
          ORDER BY name
        `,
      )
      .all(category, `%${keyword}%`);
  } else if (category) {
    rows = await db
    .prepare(
        `
          SELECT id, name, category, duration_seconds, file_url
          FROM soundscapes
          WHERE category = ?
          ORDER BY name
        `,
      )
      .all(category);
  } else if (keyword) {
    rows = await db
    .prepare(
        `
          SELECT id, name, category, duration_seconds, file_url
          FROM soundscapes
          WHERE name LIKE ?
          ORDER BY name
        `,
      )
      .all(`%${keyword}%`);
  } else {
    rows = await db
    .prepare(
        `
          SELECT id, name, category, duration_seconds, file_url
          FROM soundscapes
          ORDER BY name
        `,
      )
      .all();
  }

  return res.json({
    soundscapes: rows.map((row) => ({
      id: row.id,
      name: row.name,
      category: row.category,
      durationSeconds: row.duration_seconds,
      fileUrl: row.file_url,
    })),
  });
});

app.get('/api/soundscapes/recommended', requireAuth, async (req, res) => {
  const recent = await db
    .prepare(
      `
        SELECT quality_score
        FROM sleep_sessions
        WHERE user_id = ? AND quality_score IS NOT NULL
        ORDER BY ended_at DESC
        LIMIT 1
      `,
    )
    .get(req.user.id);

  const recommendation = await findPreferredSoundscape(
    req.user.id,
    recent?.quality_score ?? 70,
  );

  return res.json({ recommendation });
});

app.post('/api/soundscapes/:id/favorite', requireAuth, async (req, res) => {
  const soundscapeId = parsePositiveInt(req.params.id);
  if (!soundscapeId) {
    return res.status(400).json({ error: 'soundscapeId tidak valid.' });
  }

  const soundscape = await db
    .prepare(`SELECT id, name FROM soundscapes WHERE id = ? LIMIT 1`)
    .get(soundscapeId);
  if (!soundscape) {
    return res.status(404).json({ error: 'Soundscape tidak ditemukan.' });
  }

  const isFavorite =
    req.body?.isFavorite === undefined ? true : !!req.body.isFavorite;
  const timestamp = nowIso();

  await db.prepare(
    `
      INSERT INTO user_soundscape_preferences (
        user_id, soundscape_id, use_count, last_used_at, is_favorite, created_at, updated_at
      ) VALUES (?, ?, 0, NULL, ?, ?, ?)
      ON DUPLICATE KEY UPDATE
        is_favorite = VALUES(is_favorite),
        updated_at = VALUES(updated_at)
    `,
  ).run(req.user.id, soundscapeId, isFavorite ? 1 : 0, timestamp, timestamp);

  return res.json({ success: true, soundscapeId, isFavorite });
});

app.post('/api/sleep-sessions/start', requireAuth, async (req, res) => {
  const activeSession = await db
    .prepare(
      `
        SELECT id, started_at
        FROM sleep_sessions
        WHERE user_id = ? AND status = 'active' AND ended_at IS NULL
        LIMIT 1
      `,
    )
    .get(req.user.id);

  if (activeSession) {
    return res.status(409).json({
      error: 'Masih ada sesi tidur yang aktif.',
      activeSessionId: activeSession.id,
      startedAt: toIsoString(activeSession.started_at),
    });
  }

  const soundscapeIdRaw = req.body?.soundscapeId;
  const soundscapeId =
    soundscapeIdRaw === undefined || soundscapeIdRaw === null
      ? null
      : parsePositiveInt(soundscapeIdRaw);

  if (soundscapeIdRaw !== undefined && soundscapeId === null) {
    return res.status(400).json({ error: 'soundscapeId tidak valid.' });
  }

  if (soundscapeId !== null) {
    const soundscape = await db
    .prepare(`SELECT id FROM soundscapes WHERE id = ? LIMIT 1`)
      .get(soundscapeId);
    if (!soundscape) {
      return res.status(404).json({ error: 'Soundscape tidak ditemukan.' });
    }
  }

  const startedAt =
    req.body?.startedAt !== undefined
      ? parseIsoDate(req.body.startedAt)
      : new Date();

  if (!startedAt) {
    return res.status(400).json({ error: 'startedAt tidak valid (ISO date).' });
  }

  const timestamp = nowIso();

  const inserted = await db
    .prepare(
      `
        INSERT INTO sleep_sessions (
          user_id,
          soundscape_id,
          started_at,
          ended_at,
          duration_minutes,
          quality_score,
          quality_label,
          status,
          woke_up_by_alarm,
          created_at,
          updated_at
        ) VALUES (?, ?, ?, NULL, NULL, NULL, NULL, 'active', 0, ?, ?)
      `,
    )
    .run(req.user.id, soundscapeId, startedAt.toISOString(), timestamp, timestamp);

  if (soundscapeId !== null) {
    await db.prepare(
      `
        INSERT INTO user_soundscape_preferences (
          user_id,
          soundscape_id,
          use_count,
          last_used_at,
          is_favorite,
          created_at,
          updated_at
        ) VALUES (?, ?, 1, ?, 0, ?, ?)
        ON DUPLICATE KEY UPDATE
          use_count = user_soundscape_preferences.use_count + 1,
          last_used_at = VALUES(last_used_at),
          updated_at = VALUES(updated_at)
      `,
    ).run(req.user.id, soundscapeId, timestamp, timestamp, timestamp);
  }

  const sessionId = Number(inserted.lastInsertRowid);
  const session = await getSessionForUser(sessionId, req.user.id);

  return res.status(201).json({ session: mapSleepSession(session) });
});

app.get('/api/sleep-sessions/active', requireAuth, async (req, res) => {
  const active = await db
    .prepare(
      `
        SELECT
          s.*,
          sc.name AS soundscape_name
        FROM sleep_sessions s
        LEFT JOIN soundscapes sc ON sc.id = s.soundscape_id
        WHERE s.user_id = ? AND s.status = 'active' AND s.ended_at IS NULL
        LIMIT 1
      `,
    )
    .get(req.user.id);

  return res.json({ session: active ? mapSleepSession(active) : null });
});

app.post('/api/sleep-sessions/:id/sensor-samples', requireAuth, async (req, res) => {
  const sessionId = parsePositiveInt(req.params.id);
  if (!sessionId) {
    return res.status(400).json({ error: 'sessionId tidak valid.' });
  }

  const session = await getSessionForUser(sessionId, req.user.id);
  if (!session) {
    return res.status(404).json({ error: 'Sesi tidur tidak ditemukan.' });
  }
  if (session.status !== 'active' || session.ended_at) {
    return res
      .status(409)
      .json({ error: 'Sesi sudah selesai, tidak bisa menerima sensor sample.' });
  }

  const incoming = Array.isArray(req.body?.samples) ? req.body.samples : [req.body];

  if (!incoming.length) {
    return res.status(400).json({ error: 'samples tidak boleh kosong.' });
  }

  const normalized = [];

  for (let i = 0; i < incoming.length; i += 1) {
    const sample = incoming[i] || {};
    const movementLevel = normalizeLevel(sample.movementLevel);
    const noiseLevel = normalizeLevel(sample.noiseLevel);
    if (movementLevel === null || noiseLevel === null) {
      return res.status(400).json({
        error: `sample[${i}] butuh movementLevel/noiseLevel dalam rentang 0..1 atau 0..100`,
      });
    }

    const heartRate =
      sample.heartRate === undefined || sample.heartRate === null
        ? null
        : Number(sample.heartRate);
    if (
      heartRate !== null &&
      (!Number.isFinite(heartRate) || heartRate < 20 || heartRate > 220)
    ) {
      return res.status(400).json({
        error: `sample[${i}].heartRate tidak valid (20-220).`,
      });
    }

    const temperature =
      sample.temperature === undefined || sample.temperature === null
        ? null
        : Number(sample.temperature);
    if (
      temperature !== null &&
      (!Number.isFinite(temperature) || temperature < 25 || temperature > 45)
    ) {
      return res.status(400).json({
        error: `sample[${i}].temperature tidak valid (25-45 C).`,
      });
    }

    const battery =
      sample.batteryLevel === undefined || sample.batteryLevel === null
        ? null
        : Number(sample.batteryLevel);
    if (
      battery !== null &&
      (!Number.isFinite(battery) || battery < 0 || battery > 100)
    ) {
      return res.status(400).json({
        error: `sample[${i}].batteryLevel tidak valid (0-100).`,
      });
    }

    const capturedAt =
      sample.capturedAt !== undefined
        ? parseIsoDate(sample.capturedAt)
        : new Date();
    if (!capturedAt) {
      return res.status(400).json({
        error: `sample[${i}].capturedAt harus format ISO date.`,
      });
    }

    normalized.push({
      capturedAt: capturedAt.toISOString(),
      movementLevel,
      noiseLevel,
      heartRate: heartRate === null ? null : Math.round(heartRate),
      temperature:
        temperature === null ? null : Number(temperature.toFixed(2)),
      batteryLevel: battery === null ? null : Math.round(battery),
    });
  }

  const stmt = await db.prepare(
    `
      INSERT INTO sensor_samples (
        session_id,
        captured_at,
        movement_level,
        noise_level,
        heart_rate,
        temperature,
        battery_level,
        created_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    `,
  );

  const createdAt = nowIso();
  for (const sample of normalized) {
    await stmt.run(
      sessionId,
      sample.capturedAt,
      sample.movementLevel,
      sample.noiseLevel,
      sample.heartRate,
      sample.temperature,
      sample.batteryLevel,
      createdAt,
    );
  }

  return res.status(201).json({
    inserted: normalized.length,
    sessionId,
  });
});

app.post('/api/sleep-sessions/:id/stop', requireAuth, async (req, res) => {
  const sessionId = parsePositiveInt(req.params.id);
  if (!sessionId) {
    return res.status(400).json({ error: 'sessionId tidak valid.' });
  }

  const session = await getSessionForUser(sessionId, req.user.id);
  if (!session) {
    return res.status(404).json({ error: 'Sesi tidur tidak ditemukan.' });
  }
  if (session.status !== 'active' || session.ended_at) {
    return res.status(409).json({ error: 'Sesi tidur sudah dihentikan.' });
  }

  const endedAt =
    req.body?.endedAt !== undefined ? parseIsoDate(req.body.endedAt) : new Date();
  if (!endedAt) {
    return res.status(400).json({ error: 'endedAt tidak valid (ISO date).' });
  }

  const startedAt = new Date(toIsoString(session.started_at));
  if (endedAt.getTime() <= startedAt.getTime()) {
    return res
      .status(400)
      .json({ error: 'endedAt harus lebih besar dari startedAt.' });
  }

  const durationMinutes = Math.max(
    1,
    Math.round((endedAt.getTime() - startedAt.getTime()) / 60000),
  );

  const sensorStats = await db
    .prepare(
      `
        SELECT
          COUNT(*) AS sample_count,
          COALESCE(AVG(movement_level), 0) AS avg_movement,
          COALESCE(AVG(noise_level), 0) AS avg_noise
        FROM sensor_samples
        WHERE session_id = ?
      `,
    )
    .get(sessionId);

  const settings = await getSettings(req.user.id);
  const targetSleepHours = Number(settings.targetSleepHours || 8);

  let score;
  let label;
  let factors;
  if (req.body?.qualityOverride !== undefined) {
    const override = Number(req.body.qualityOverride);
    if (!Number.isFinite(override) || override < 0 || override > 100) {
      return res
        .status(400)
        .json({ error: 'qualityOverride harus rentang 0-100.' });
    }
    score = Math.round(override);
    label = qualityLabel(score);
    factors = null;
  } else {
    const calculated = calculateSleepQuality({
      durationMinutes,
      targetSleepHours,
      avgMovement: Number(sensorStats.avg_movement || 0),
      avgNoise: Number(sensorStats.avg_noise || 0),
    });
    score = calculated.score;
    label = calculated.label;
    factors = calculated.factors;
  }

  await db.prepare(
    `
      UPDATE sleep_sessions
      SET
        ended_at = ?,
        duration_minutes = ?,
        quality_score = ?,
        quality_label = ?,
        status = 'completed',
        woke_up_by_alarm = ?,
        updated_at = ?
      WHERE id = ?
    `,
  ).run(
    endedAt.toISOString(),
    durationMinutes,
    score,
    label,
    req.body?.wokeUpByAlarm ? 1 : 0,
    nowIso(),
    sessionId,
  );

  const updated = await getSessionForUser(sessionId, req.user.id);

  return res.json({
    session: mapSleepSession(updated),
    qualityFactors: factors,
    sensorSummary: {
      sampleCount: Number(sensorStats.sample_count || 0),
      avgMovementLevel: Number(Number(sensorStats.avg_movement || 0).toFixed(4)),
      avgNoiseLevel: Number(Number(sensorStats.avg_noise || 0).toFixed(4)),
    },
  });
});

app.get('/api/sleep-sessions/history', requireAuth, async (req, res) => {
  const limit = clamp(parsePositiveInt(req.query?.limit) || 20, 1, 100);
  const offset = clamp(Number(req.query?.offset) || 0, 0, 5000);

  const rows = await db
    .prepare(
      `
        SELECT
          s.*,
          sc.name AS soundscape_name
        FROM sleep_sessions s
        LEFT JOIN soundscapes sc ON sc.id = s.soundscape_id
        WHERE s.user_id = ?
        ORDER BY s.started_at DESC
        LIMIT ? OFFSET ?
      `,
    )
    .all(req.user.id, limit, offset);

  return res.json({
    sessions: rows.map(mapSleepSession),
    pagination: { limit, offset },
  });
});

app.get('/api/sleep-sessions/:id', requireAuth, async (req, res) => {
  const sessionId = parsePositiveInt(req.params.id);
  if (!sessionId) {
    return res.status(400).json({ error: 'sessionId tidak valid.' });
  }

  const session = await getSessionForUser(sessionId, req.user.id);
  if (!session) {
    return res.status(404).json({ error: 'Sesi tidur tidak ditemukan.' });
  }

  const sampleRows = await db
    .prepare(
      `
        SELECT
          id,
          captured_at,
          movement_level,
          noise_level,
          heart_rate,
          temperature,
          battery_level
        FROM sensor_samples
        WHERE session_id = ?
        ORDER BY captured_at ASC
        LIMIT 1000
      `,
    )
    .all(sessionId);

  const samples = sampleRows.map((sample) => ({
      id: sample.id,
      capturedAt: toIsoString(sample.captured_at),
      movementLevel: sample.movement_level,
      noiseLevel: sample.noise_level,
      heartRate: sample.heart_rate,
      temperature: sample.temperature,
      batteryLevel: sample.battery_level,
    }));

  return res.json({
    session: mapSleepSession(session),
    sensorSamples: samples,
  });
});

app.post('/api/alarm/recommendation', requireAuth, async (req, res) => {
  const plannedWakeAt = parseIsoDate(req.body?.plannedWakeAt);
  if (!plannedWakeAt) {
    return res
      .status(400)
      .json({ error: 'plannedWakeAt wajib format ISO date.' });
  }

  const windowMinutesRaw = Number(req.body?.windowMinutes ?? 30);
  if (
    !Number.isFinite(windowMinutesRaw) ||
    windowMinutesRaw < 5 ||
    windowMinutesRaw > 180
  ) {
    return res
      .status(400)
      .json({ error: 'windowMinutes harus antara 5 - 180 menit.' });
  }
  const windowMinutes = Math.round(windowMinutesRaw);
  const windowStart = new Date(plannedWakeAt.getTime() - windowMinutes * 60000);

  let session;
  const requestedSessionId = req.body?.sessionId
    ? parsePositiveInt(req.body.sessionId)
    : null;

  if (req.body?.sessionId !== undefined && !requestedSessionId) {
    return res.status(400).json({ error: 'sessionId tidak valid.' });
  }

  if (requestedSessionId) {
    session = await getSessionForUser(requestedSessionId, req.user.id);
  } else {
    session = await db
    .prepare(
        `
          SELECT
            s.*,
            sc.name AS soundscape_name
          FROM sleep_sessions s
          LEFT JOIN soundscapes sc ON sc.id = s.soundscape_id
          WHERE s.user_id = ?
          ORDER BY s.started_at DESC
          LIMIT 1
        `,
      )
      .get(req.user.id);
  }

  if (!session) {
    return res.json({
      sessionId: null,
      plannedWakeAt: plannedWakeAt.toISOString(),
      windowMinutes,
      windowStart: windowStart.toISOString(),
      windowEnd: plannedWakeAt.toISOString(),
      recommendedRingAt: plannedWakeAt.toISOString(),
      reason:
        'Belum ada sesi/sensor data. Alarm dipasang di akhir rentang bangun.',
    });
  }

  const samples = await db
    .prepare(
      `
        SELECT
          captured_at,
          movement_level,
          noise_level,
          heart_rate
        FROM sensor_samples
        WHERE session_id = ?
          AND captured_at >= ?
          AND captured_at <= ?
        ORDER BY captured_at ASC
      `,
    )
    .all(session.id, windowStart.toISOString(), plannedWakeAt.toISOString());

  const candidate = samples.find(
    (sample) =>
      sample.movement_level <= 0.35 &&
      sample.noise_level <= 0.45 &&
      (sample.heart_rate === null || sample.heart_rate <= 95),
  );

  const recommendedRingAt = candidate
    ? toIsoString(candidate.captured_at)
    : plannedWakeAt.toISOString();

  return res.json({
    sessionId: session.id,
    plannedWakeAt: plannedWakeAt.toISOString(),
    windowMinutes,
    windowStart: windowStart.toISOString(),
    windowEnd: plannedWakeAt.toISOString(),
    recommendedRingAt,
    reason: candidate
      ? 'Terdeteksi fase tidur ringan dalam rentang bangun.'
      : 'Tidak ada fase tidur ringan, alarm dipasang di akhir rentang.',
    analyzedSampleCount: samples.length,
  });
});

app.get('/api/journal', requireAuth, async (req, res) => {
  const limit = clamp(parsePositiveInt(req.query?.limit) || 20, 1, 100);
  const rows = await db
    .prepare(
      `
        SELECT *
        FROM notes
        WHERE user_id = ?
        ORDER BY created_at DESC
        LIMIT ?
      `,
    )
    .all(req.user.id, limit);

  return res.json({ notes: rows.map(mapNote) });
});

app.post('/api/journal', requireAuth, async (req, res) => {
  const titleRaw = req.body?.title;
  const dreamText = String(req.body?.dreamText || '').trim();
  const moodRaw = req.body?.mood;
  const voiceNoteUrlRaw = req.body?.voiceNoteUrl;
  const wakeUpAtRaw = req.body?.wokeUpAt;
  const sleepSessionIdRaw = req.body?.sleepSessionId;

  if (!dreamText || dreamText.length < 5) {
    return res
      .status(400)
      .json({ error: 'dreamText wajib diisi minimal 5 karakter.' });
  }

  let sleepSessionId = null;
  if (sleepSessionIdRaw !== undefined && sleepSessionIdRaw !== null) {
    sleepSessionId = parsePositiveInt(sleepSessionIdRaw);
    if (!sleepSessionId) {
      return res.status(400).json({ error: 'sleepSessionId tidak valid.' });
    }

    const session = await getSessionForUser(sleepSessionId, req.user.id);
    if (!session) {
      return res
        .status(404)
        .json({ error: 'sleepSession tidak ditemukan untuk user ini.' });
    }
  }

  let wokeUpAt = null;
  if (wakeUpAtRaw !== undefined && wakeUpAtRaw !== null && wakeUpAtRaw !== '') {
    const date = parseIsoDate(wakeUpAtRaw);
    if (!date) {
      return res.status(400).json({ error: 'wokeUpAt harus ISO date.' });
    }
    wokeUpAt = date.toISOString();
  }

  const createdAt = nowIso();
  const inserted = await db
    .prepare(
      `
        INSERT INTO notes (
          user_id,
          sleep_session_id,
          title,
          dream_text,
          mood,
          voice_note_url,
          woke_up_at,
          created_at,
          updated_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
      `,
    )
    .run(
      req.user.id,
      sleepSessionId,
      titleRaw ? String(titleRaw).trim() : null,
      dreamText,
      moodRaw ? String(moodRaw).trim() : null,
      voiceNoteUrlRaw ? String(voiceNoteUrlRaw).trim() : null,
      wokeUpAt,
      createdAt,
      createdAt,
    );

  const noteId = Number(inserted.lastInsertRowid);
  const note = await db
    .prepare(`SELECT * FROM notes WHERE id = ? AND user_id = ? LIMIT 1`)
    .get(noteId, req.user.id);

  return res.status(201).json({ note: mapNote(note) });
});

app.patch('/api/journal/:id', requireAuth, async (req, res) => {
  const noteId = parsePositiveInt(req.params.id);
  if (!noteId) {
    return res.status(400).json({ error: 'noteId tidak valid.' });
  }

  const existing = await db
    .prepare(`SELECT * FROM notes WHERE id = ? AND user_id = ? LIMIT 1`)
    .get(noteId, req.user.id);
  if (!existing) {
    return res.status(404).json({ error: 'Catatan tidak ditemukan.' });
  }

  const updates = [];
  const values = [];

  if (req.body?.title !== undefined) {
    updates.push('title = ?');
    values.push(String(req.body.title || '').trim() || null);
  }

  if (req.body?.dreamText !== undefined) {
    const text = String(req.body.dreamText || '').trim();
    if (!text || text.length < 5) {
      return res
        .status(400)
        .json({ error: 'dreamText minimal 5 karakter.' });
    }
    updates.push('dream_text = ?');
    values.push(text);
  }

  if (req.body?.mood !== undefined) {
    updates.push('mood = ?');
    values.push(String(req.body.mood || '').trim() || null);
  }

  if (req.body?.voiceNoteUrl !== undefined) {
    updates.push('voice_note_url = ?');
    values.push(String(req.body.voiceNoteUrl || '').trim() || null);
  }

  if (req.body?.wokeUpAt !== undefined) {
    if (req.body.wokeUpAt === null || req.body.wokeUpAt === '') {
      updates.push('woke_up_at = ?');
      values.push(null);
    } else {
      const date = parseIsoDate(req.body.wokeUpAt);
      if (!date) {
        return res.status(400).json({ error: 'wokeUpAt harus ISO date.' });
      }
      updates.push('woke_up_at = ?');
      values.push(date.toISOString());
    }
  }

  if (updates.length === 0) {
    return res.status(400).json({ error: 'Tidak ada perubahan data.' });
  }

  updates.push('updated_at = ?');
  values.push(nowIso());
  values.push(noteId, req.user.id);

  await db.prepare(
    `
      UPDATE notes
      SET ${updates.join(', ')}
      WHERE id = ? AND user_id = ?
    `,
  ).run(...values);

  const updated = await db
    .prepare(`SELECT * FROM notes WHERE id = ? AND user_id = ? LIMIT 1`)
    .get(noteId, req.user.id);

  return res.json({ note: mapNote(updated) });
});

app.delete('/api/journal/:id', requireAuth, async (req, res) => {
  const noteId = parsePositiveInt(req.params.id);
  if (!noteId) {
    return res.status(400).json({ error: 'noteId tidak valid.' });
  }

  const removed = await db
    .prepare(`DELETE FROM notes WHERE id = ? AND user_id = ?`)
    .run(noteId, req.user.id);

  if (removed.changes === 0) {
    return res.status(404).json({ error: 'Catatan tidak ditemukan.' });
  }

  return res.json({ success: true });
});

app.get('/api/dashboard', requireAuth, async (req, res) => {
  const rangeDays = clamp(parsePositiveInt(req.query?.rangeDays) || 7, 7, 30);
  const now = new Date();
  const since = new Date(now.getTime() - rangeDays * 24 * 60 * 60 * 1000);
  const sinceIso = since.toISOString();

  const summary = await db
    .prepare(
      `
        SELECT
          COUNT(*) AS total_sessions,
          COALESCE(AVG(quality_score), 0) AS avg_quality_score,
          COALESCE(SUM(duration_minutes), 0) AS total_sleep_minutes
        FROM sleep_sessions
        WHERE user_id = ?
          AND status = 'completed'
          AND ended_at >= ?
      `,
    )
    .get(req.user.id, sinceIso);

  const dailyRows = await db
    .prepare(
      `
        SELECT
          SUBSTRING(ended_at, 1, 10) AS day_key,
          COUNT(*) AS sessions_count,
          COALESCE(SUM(duration_minutes), 0) AS sleep_minutes,
          COALESCE(AVG(quality_score), 0) AS avg_quality
        FROM sleep_sessions
        WHERE user_id = ?
          AND status = 'completed'
          AND ended_at >= ?
        GROUP BY day_key
        ORDER BY day_key ASC
      `,
    )
    .all(req.user.id, sinceIso);

  const chartMap = new Map();
  for (const row of dailyRows) {
    chartMap.set(row.day_key, {
      date: row.day_key,
      sessionsCount: Number(row.sessions_count),
      sleepMinutes: Number(row.sleep_minutes),
      averageQualityScore: Number(Number(row.avg_quality).toFixed(2)),
    });
  }

  const chart = [];
  for (let i = rangeDays - 1; i >= 0; i -= 1) {
    const day = new Date(now.getTime() - i * 24 * 60 * 60 * 1000);
    const key = day.toISOString().slice(0, 10);
    chart.push(
      chartMap.get(key) || {
        date: key,
        sessionsCount: 0,
        sleepMinutes: 0,
        averageQualityScore: 0,
      },
    );
  }

  const streakRows = await db
    .prepare(
      `
        SELECT DISTINCT SUBSTRING(ended_at, 1, 10) AS day_key
        FROM sleep_sessions
        WHERE user_id = ?
          AND status = 'completed'
        ORDER BY day_key ASC
      `,
    )
    .all(req.user.id);

  const daySet = new Set(streakRows.map((row) => row.day_key));
  let bestStreak = 0;
  let running = 0;
  let prevDay = null;
  for (const row of streakRows) {
    const day = new Date(`${row.day_key}T00:00:00.000Z`);
    if (!prevDay) {
      running = 1;
    } else {
      const delta = (day.getTime() - prevDay.getTime()) / (24 * 60 * 60 * 1000);
      running = delta === 1 ? running + 1 : 1;
    }
    if (running > bestStreak) {
      bestStreak = running;
    }
    prevDay = day;
  }

  let currentStreak = 0;
  let cursor = new Date();
  cursor.setUTCHours(0, 0, 0, 0);
  while (daySet.has(cursor.toISOString().slice(0, 10))) {
    currentStreak += 1;
    cursor = new Date(cursor.getTime() - 24 * 60 * 60 * 1000);
  }

  if (currentStreak === 0) {
    const yesterday = new Date();
    yesterday.setUTCHours(0, 0, 0, 0);
    yesterday.setUTCDate(yesterday.getUTCDate() - 1);
    if (daySet.has(yesterday.toISOString().slice(0, 10))) {
      currentStreak = 1;
    }
  }

  const settings = await getSettings(req.user.id);
  const targetSleepMinutes = Number(settings.targetSleepHours) * 60;

  const healthyDays = await db
    .prepare(
      `
        SELECT COUNT(*) AS healthy_days
        FROM sleep_sessions
        WHERE user_id = ?
          AND status = 'completed'
          AND duration_minutes >= ?
          AND ended_at >= ?
      `,
    )
    .get(
      req.user.id,
      targetSleepMinutes,
      new Date(now.getTime() - 7 * 24 * 60 * 60 * 1000).toISOString(),
    );

  const challengeGoalDays = 7;
  const challengeCompletedDays = Number(healthyDays.healthy_days || 0);
  const challengeProgress = Math.round(
    clamp((challengeCompletedDays / challengeGoalDays) * 100, 0, 100),
  );

  const averageQualityScore = Number(Number(summary.avg_quality_score || 0).toFixed(2));
  const recommendation = await findPreferredSoundscape(req.user.id, averageQualityScore);

  const insights =
    averageQualityScore >= 80
      ? 'Pola tidur stabil. Pertahankan jadwal tidurmu untuk hasil konsisten.'
      : averageQualityScore >= 65
        ? 'Kualitas tidur cukup baik, namun masih bisa ditingkatkan dengan rutinitas lebih konsisten.'
        : 'Kualitas tidur sedang menurun. Coba tidur lebih awal dan gunakan soundscape relaksasi.';

  return res.json({
    summary: {
      totalSessions: Number(summary.total_sessions || 0),
      averageQualityScore,
      totalSleepMinutes: Number(summary.total_sleep_minutes || 0),
      totalSleepHours: Number(
        (Number(summary.total_sleep_minutes || 0) / 60).toFixed(2),
      ),
      currentStreakDays: currentStreak,
      bestStreakDays: bestStreak,
    },
    challenge: {
      label: 'Tantangan Tidur Sehat 7 Hari',
      goalDays: challengeGoalDays,
      completedDays: challengeCompletedDays,
      progressPercent: challengeProgress,
    },
    chart,
    recommendation,
    insights,
  });
});

app.post('/api/feedback', requireAuth, async (req, res) => {
  const message = String(req.body?.message || '').trim();
  if (!message) {
    return res.status(400).json({ error: 'message wajib diisi.' });
  }

  const ratingRaw = req.body?.rating;
  const rating =
    ratingRaw === undefined || ratingRaw === null ? null : Number(ratingRaw);
  if (rating !== null && (!Number.isFinite(rating) || rating < 1 || rating > 5)) {
    return res.status(400).json({ error: 'rating harus 1 sampai 5.' });
  }

  await db.prepare(
    `
      INSERT INTO feedbacks (user_id, message, rating, created_at)
      VALUES (?, ?, ?, ?)
    `,
  ).run(req.user.id, message, rating === null ? null : Math.round(rating), nowIso());

  return res.status(201).json({ success: true });
});

app.post('/api/contact', requireAuth, async (req, res) => {
  const subject = String(req.body?.subject || '').trim();
  const message = String(req.body?.message || '').trim();
  if (!message) {
    return res.status(400).json({ error: 'message wajib diisi.' });
  }

  await db.prepare(
    `
      INSERT INTO contact_messages (user_id, subject, message, created_at)
      VALUES (?, ?, ?, ?)
    `,
  ).run(req.user.id, subject || null, message, nowIso());

  return res.status(201).json({ success: true });
});

app.use((req, res) => {
  return res.status(404).json({
    error: 'Endpoint tidak ditemukan.',
    path: req.path,
  });
});

app.use((error, _req, res, _next) => {
  // Keep server response generic, but log stack for debugging.
  // eslint-disable-next-line no-console
  console.error(error);
  return res.status(500).json({ error: 'Terjadi kesalahan pada server.' });
});

const port = Number(process.env.PORT || 8080);
async function start() {
  await initDatabase();

  const server = app.listen(port, () => {
    // eslint-disable-next-line no-console
    console.log(`NozataSleep backend running on http://localhost:${port}`);
  });

  const shutdown = async (signal) => {
    // eslint-disable-next-line no-console
    console.log(`${signal} received, stopping server...`);
    server.close(async () => {
      await closeDatabase();
      process.exit(0);
    });
  };

  process.on('SIGINT', () => shutdown('SIGINT'));
  process.on('SIGTERM', () => shutdown('SIGTERM'));
}

start().catch((error) => {
  // eslint-disable-next-line no-console
  console.error('Failed to start NozataSleep backend:', error);
  process.exit(1);
});




