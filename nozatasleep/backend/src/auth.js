const crypto = require('node:crypto');
const { ensureUserSettings } = require('./db');

const tokenTtlDays = Number(process.env.TOKEN_TTL_DAYS || 30);
const passwordKeyLength = 64;

function toIsoNow() {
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

function hashPassword(password) {
  const salt = crypto.randomBytes(16).toString('hex');
  const derivedKey = crypto
    .scryptSync(password, salt, passwordKeyLength)
    .toString('hex');
  return `${salt}:${derivedKey}`;
}

function verifyPassword(password, storedHash) {
  if (!storedHash || !storedHash.includes(':')) {
    return false;
  }

  const [salt, hash] = storedHash.split(':');
  const calculated = crypto
    .scryptSync(password, salt, passwordKeyLength)
    .toString('hex');
  return crypto.timingSafeEqual(
    Buffer.from(hash, 'hex'),
    Buffer.from(calculated, 'hex'),
  );
}

function generateToken() {
  return crypto.randomBytes(32).toString('hex');
}

async function createAuthToken(db, userId) {
  const createdAt = toIsoNow();
  const expiresAt = new Date(
    Date.now() + tokenTtlDays * 24 * 60 * 60 * 1000,
  ).toISOString();
  const token = generateToken();

  await db.prepare(
    `
      INSERT INTO auth_tokens (user_id, token, created_at, expires_at)
      VALUES (?, ?, ?, ?)
    `,
  ).run(userId, token, createdAt, expiresAt);

  return { token, expiresAt };
}

function sanitizeUser(userRow) {
  return {
    id: userRow.id,
    name: userRow.name,
    username: userRow.username,
    email: userRow.email,
    avatarUrl: userRow.avatar_url,
    createdAt: toIsoString(userRow.created_at),
    updatedAt: toIsoString(userRow.updated_at),
  };
}

function bearerFromHeaders(headers) {
  const authHeader = headers.authorization || headers.Authorization;
  if (!authHeader || typeof authHeader !== 'string') {
    return null;
  }

  const [scheme, token] = authHeader.split(' ');
  if (scheme !== 'Bearer' || !token) {
    return null;
  }
  return token.trim();
}

function authMiddleware(db) {
  return async (req, res, next) => {
    try {
      const token = bearerFromHeaders(req.headers);
      if (!token) {
        return res.status(401).json({ error: 'Missing bearer token' });
      }

      const row = await db
        .prepare(
          `
            SELECT
              t.token,
              t.expires_at,
              t.revoked_at,
              u.id,
              u.name,
              u.username,
              u.email,
              u.avatar_url,
              u.created_at,
              u.updated_at,
              u.deleted_at
            FROM auth_tokens t
            JOIN users u ON u.id = t.user_id
            WHERE t.token = ?
            LIMIT 1
          `,
        )
        .get(token);

      if (!row) {
        return res.status(401).json({ error: 'Invalid token' });
      }

      if (row.revoked_at) {
        return res.status(401).json({ error: 'Token already revoked' });
      }

      if (row.deleted_at) {
        return res.status(401).json({ error: 'User is deleted' });
      }

      if (new Date(toIsoString(row.expires_at)).getTime() <= Date.now()) {
        return res.status(401).json({ error: 'Token expired' });
      }

      await ensureUserSettings(row.id);
      req.authToken = token;
      req.user = sanitizeUser(row);
      return next();
    } catch (error) {
      return next(error);
    }
  };
}

module.exports = {
  authMiddleware,
  bearerFromHeaders,
  createAuthToken,
  hashPassword,
  sanitizeUser,
  verifyPassword,
};
