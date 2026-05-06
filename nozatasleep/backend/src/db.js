const mysql = require('mysql2/promise');

const dbConfig = {
  host: process.env.DB_HOST || '127.0.0.1',
  port: Number(process.env.DB_PORT || 3306),
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'nozatasleep_v2',
  waitForConnections: true,
  connectionLimit: Number(process.env.DB_POOL_LIMIT || 10),
  queueLimit: 0,
  timezone: 'Z',
  dateStrings: true,
  decimalNumbers: true,
};

let pool;

function ensurePool() {
  if (!pool) {
    throw new Error('Database belum diinisialisasi. Jalankan initDatabase() dulu.');
  }
}

const isoRegex =
  /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d{1,6})?Z$/;

function toMysqlDateTime(input) {
  const date = input instanceof Date ? input : new Date(input);
  if (Number.isNaN(date.getTime())) {
    return input;
  }

  const yyyy = date.getUTCFullYear();
  const mm = String(date.getUTCMonth() + 1).padStart(2, '0');
  const dd = String(date.getUTCDate()).padStart(2, '0');
  const hh = String(date.getUTCHours()).padStart(2, '0');
  const min = String(date.getUTCMinutes()).padStart(2, '0');
  const sec = String(date.getUTCSeconds()).padStart(2, '0');
  const ms = String(date.getUTCMilliseconds()).padStart(3, '0');
  return `${yyyy}-${mm}-${dd} ${hh}:${min}:${sec}.${ms}`;
}

function normalizeParams(params) {
  return params.map((value) => {
    if (value === null || value === undefined) {
      return value;
    }

    if (value instanceof Date) {
      return toMysqlDateTime(value);
    }

    if (typeof value === 'string' && isoRegex.test(value)) {
      return toMysqlDateTime(value);
    }

    return value;
  });
}

const db = {
  prepare(sql) {
    return {
      async run(...params) {
        ensurePool();
        const [result] = await pool.execute(sql, normalizeParams(params));
        return {
          lastInsertRowid: Number(result.insertId || 0),
          changes: Number(result.affectedRows || 0),
        };
      },
      async get(...params) {
        ensurePool();
        const [rows] = await pool.execute(sql, normalizeParams(params));
        return rows[0];
      },
      async all(...params) {
        ensurePool();
        const [rows] = await pool.execute(sql, normalizeParams(params));
        return rows;
      },
    };
  },
};

const defaultSoundscapes = [
  {
    name: 'Mountain Sound',
    category: 'nature',
    durationSeconds: 3600,
    fileUrl: 'https://cdn.nozatasleep.local/soundscapes/mountain.mp3',
  },
  {
    name: 'Ocean Waves',
    category: 'ocean',
    durationSeconds: 3600,
    fileUrl: 'https://cdn.nozatasleep.local/soundscapes/ocean-waves.mp3',
  },
  {
    name: 'Rain Sound',
    category: 'rain',
    durationSeconds: 3600,
    fileUrl: 'https://cdn.nozatasleep.local/soundscapes/rain.mp3',
  },
  {
    name: 'Gentle Breeze',
    category: 'wind',
    durationSeconds: 3600,
    fileUrl: 'https://cdn.nozatasleep.local/soundscapes/gentle-breeze.mp3',
  },
  {
    name: 'Waterfall',
    category: 'water',
    durationSeconds: 3600,
    fileUrl: 'https://cdn.nozatasleep.local/soundscapes/waterfall.mp3',
  },
];

async function initDatabase() {
  const bootstrapConnection = await mysql.createConnection({
    host: dbConfig.host,
    port: dbConfig.port,
    user: dbConfig.user,
    password: dbConfig.password,
    timezone: 'Z',
  });

  await bootstrapConnection.query(
    `CREATE DATABASE IF NOT EXISTS \`${dbConfig.database}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci`,
  );
  await bootstrapConnection.end();

  pool = mysql.createPool(dbConfig);

  await validateExistingSchemaCompatibility();

  await pool.query(`
    CREATE TABLE IF NOT EXISTS users (
      id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
      name VARCHAR(80) NOT NULL,
      username VARCHAR(30) UNIQUE,
      email VARCHAR(191) NOT NULL UNIQUE,
      password_hash VARCHAR(255) NOT NULL,
      avatar_url TEXT NULL,
      created_at DATETIME(3) NOT NULL,
      updated_at DATETIME(3) NOT NULL,
      deleted_at DATETIME(3) NULL,
      KEY idx_users_email_deleted (email, deleted_at)
    ) ENGINE=InnoDB;
  `);

  await pool.query(`
    CREATE TABLE IF NOT EXISTS settings (
      id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
      user_id BIGINT UNSIGNED NOT NULL UNIQUE,
      notifications_enabled TINYINT(1) NOT NULL DEFAULT 1,
      theme VARCHAR(20) NOT NULL DEFAULT 'dark',
      alarm_volume DECIMAL(3,2) NOT NULL DEFAULT 0.70,
      preferred_bedtime CHAR(5) DEFAULT '22:00',
      wake_window_start CHAR(5) DEFAULT '06:00',
      wake_window_end CHAR(5) DEFAULT '07:00',
      target_sleep_hours DECIMAL(3,1) NOT NULL DEFAULT 8.0,
      created_at DATETIME(3) NOT NULL,
      updated_at DATETIME(3) NOT NULL,
      CONSTRAINT fk_settings_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
    ) ENGINE=InnoDB;
  `);

  await pool.query(`
    CREATE TABLE IF NOT EXISTS soundscapes (
      id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
      name VARCHAR(80) NOT NULL UNIQUE,
      category VARCHAR(40) NOT NULL,
      duration_seconds INT UNSIGNED NOT NULL,
      file_url TEXT NOT NULL,
      created_at DATETIME(3) NOT NULL
    ) ENGINE=InnoDB;
  `);

  await pool.query(`
    CREATE TABLE IF NOT EXISTS user_soundscape_preferences (
      id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
      user_id BIGINT UNSIGNED NOT NULL,
      soundscape_id BIGINT UNSIGNED NOT NULL,
      use_count INT UNSIGNED NOT NULL DEFAULT 0,
      last_used_at DATETIME(3) NULL,
      is_favorite TINYINT(1) NOT NULL DEFAULT 0,
      created_at DATETIME(3) NOT NULL,
      updated_at DATETIME(3) NOT NULL,
      UNIQUE KEY uq_user_soundscape (user_id, soundscape_id),
      KEY idx_user_soundscape_favorite (user_id, is_favorite, updated_at),
      CONSTRAINT fk_user_soundscape_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
      CONSTRAINT fk_user_soundscape_soundscape
        FOREIGN KEY (soundscape_id) REFERENCES soundscapes(id) ON DELETE CASCADE
    ) ENGINE=InnoDB;
  `);

  await pool.query(`
    CREATE TABLE IF NOT EXISTS sleep_sessions (
      id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
      user_id BIGINT UNSIGNED NOT NULL,
      soundscape_id BIGINT UNSIGNED NULL,
      started_at DATETIME(3) NOT NULL,
      ended_at DATETIME(3) NULL,
      duration_minutes INT NULL,
      quality_score INT NULL,
      quality_label VARCHAR(20) NULL,
      status ENUM('active','completed','cancelled') NOT NULL DEFAULT 'active',
      woke_up_by_alarm TINYINT(1) NOT NULL DEFAULT 0,
      created_at DATETIME(3) NOT NULL,
      updated_at DATETIME(3) NOT NULL,
      KEY idx_sleep_sessions_user_started (user_id, started_at),
      KEY idx_sleep_sessions_user_status (user_id, status, ended_at),
      CONSTRAINT fk_sleep_sessions_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
      CONSTRAINT fk_sleep_sessions_soundscape
        FOREIGN KEY (soundscape_id) REFERENCES soundscapes(id) ON DELETE SET NULL
    ) ENGINE=InnoDB;
  `);

  await pool.query(`
    CREATE TABLE IF NOT EXISTS sensor_samples (
      id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
      session_id BIGINT UNSIGNED NOT NULL,
      captured_at DATETIME(3) NOT NULL,
      movement_level DECIMAL(6,4) NOT NULL,
      noise_level DECIMAL(6,4) NOT NULL,
      heart_rate INT NULL,
      temperature DECIMAL(5,2) NULL,
      battery_level INT NULL,
      created_at DATETIME(3) NOT NULL,
      KEY idx_sensor_samples_session_time (session_id, captured_at),
      CONSTRAINT fk_sensor_samples_session
        FOREIGN KEY (session_id) REFERENCES sleep_sessions(id) ON DELETE CASCADE
    ) ENGINE=InnoDB;
  `);

  await pool.query(`
    CREATE TABLE IF NOT EXISTS notes (
      id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
      user_id BIGINT UNSIGNED NOT NULL,
      sleep_session_id BIGINT UNSIGNED NULL,
      title VARCHAR(120) NULL,
      dream_text TEXT NOT NULL,
      mood VARCHAR(30) NULL,
      voice_note_url TEXT NULL,
      woke_up_at DATETIME(3) NULL,
      created_at DATETIME(3) NOT NULL,
      updated_at DATETIME(3) NOT NULL,
      KEY idx_notes_user_created (user_id, created_at),
      CONSTRAINT fk_notes_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
      CONSTRAINT fk_notes_sleep_session
        FOREIGN KEY (sleep_session_id) REFERENCES sleep_sessions(id) ON DELETE SET NULL
    ) ENGINE=InnoDB;
  `);

  await pool.query(`
    CREATE TABLE IF NOT EXISTS feedbacks (
      id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
      user_id BIGINT UNSIGNED NULL,
      message TEXT NOT NULL,
      rating INT NULL,
      created_at DATETIME(3) NOT NULL,
      KEY idx_feedbacks_user_created (user_id, created_at),
      CONSTRAINT fk_feedbacks_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
    ) ENGINE=InnoDB;
  `);

  await pool.query(`
    CREATE TABLE IF NOT EXISTS contact_messages (
      id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
      user_id BIGINT UNSIGNED NULL,
      subject VARCHAR(150) NULL,
      message TEXT NOT NULL,
      created_at DATETIME(3) NOT NULL,
      KEY idx_contact_user_created (user_id, created_at),
      CONSTRAINT fk_contact_messages_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
    ) ENGINE=InnoDB;
  `);

  await pool.query(`
    CREATE TABLE IF NOT EXISTS auth_tokens (
      id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
      user_id BIGINT UNSIGNED NOT NULL,
      token CHAR(64) NOT NULL UNIQUE,
      created_at DATETIME(3) NOT NULL,
      expires_at DATETIME(3) NOT NULL,
      revoked_at DATETIME(3) NULL,
      KEY idx_auth_tokens_user (user_id),
      KEY idx_auth_tokens_token (token),
      KEY idx_auth_tokens_expired (expires_at, revoked_at),
      CONSTRAINT fk_auth_tokens_user
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
    ) ENGINE=InnoDB;
  `);

  const now = new Date().toISOString().slice(0, 23).replace('T', ' ');
  await pool.query(
    `
      INSERT INTO soundscapes (name, category, duration_seconds, file_url, created_at)
      VALUES ?
      ON DUPLICATE KEY UPDATE
        category = VALUES(category),
        duration_seconds = VALUES(duration_seconds),
        file_url = VALUES(file_url)
    `,
    [
      defaultSoundscapes.map((item) => [
        item.name,
        item.category,
        item.durationSeconds,
        item.fileUrl,
        now,
      ]),
    ],
  );
}

async function validateExistingSchemaCompatibility() {
  const rules = [
    { table: 'users', required: ['id', 'email', 'password_hash'] },
    { table: 'settings', required: ['user_id', 'theme', 'target_sleep_hours'] },
    { table: 'soundscapes', required: ['id', 'name', 'category'] },
    {
      table: 'user_soundscape_preferences',
      required: ['user_id', 'soundscape_id', 'is_favorite'],
    },
    { table: 'sleep_sessions', required: ['id', 'user_id', 'started_at', 'status'] },
    { table: 'sensor_samples', required: ['id', 'session_id', 'captured_at'] },
    { table: 'notes', required: ['id', 'user_id', 'dream_text'] },
    { table: 'feedbacks', required: ['id', 'message'] },
    { table: 'contact_messages', required: ['id', 'message'] },
    { table: 'auth_tokens', required: ['id', 'user_id', 'token', 'expires_at'] },
  ];

  for (const rule of rules) {
    const [tableRows] = await pool.execute(
      `
        SELECT COUNT(*) AS table_count
        FROM information_schema.tables
        WHERE table_schema = ? AND table_name = ?
      `,
      [dbConfig.database, rule.table],
    );

    const tableExists = Number(tableRows[0]?.table_count || 0) > 0;
    if (!tableExists) {
      continue;
    }

    const [columnRows] = await pool.execute(
      `
        SELECT column_name
        FROM information_schema.columns
        WHERE table_schema = ? AND table_name = ?
      `,
      [dbConfig.database, rule.table],
    );

    const existingColumns = new Set(
      columnRows.map((row) => String(row.column_name).toLowerCase()),
    );
    const missing = rule.required.filter(
      (column) => !existingColumns.has(column.toLowerCase()),
    );

    if (missing.length > 0) {
      throw new Error(
        `Schema tidak kompatibel di table "${rule.table}". Missing column: ${missing.join(
          ', ',
        )}. Jalankan audit file sql/nozatasleep_schema_gap_check.sql atau pakai DB_NAME baru.`,
      );
    }
  }
}

async function ensureUserSettings(userId) {
  const now = new Date().toISOString().slice(0, 23).replace('T', ' ');
  await db
    .prepare(
      `
        INSERT INTO settings (
          user_id,
          notifications_enabled,
          theme,
          alarm_volume,
          preferred_bedtime,
          wake_window_start,
          wake_window_end,
          target_sleep_hours,
          created_at,
          updated_at
        ) VALUES (?, 1, 'dark', 0.7, '22:00', '06:00', '07:00', 8.0, ?, ?)
        ON DUPLICATE KEY UPDATE user_id = user_id
      `,
    )
    .run(userId, now, now);
}

async function closeDatabase() {
  if (pool) {
    await pool.end();
    pool = null;
  }
}

module.exports = {
  db,
  dbConfig,
  initDatabase,
  ensureUserSettings,
  closeDatabase,
};
