-- Template migrasi dari schema lama ke schema backend NozataSleep (MySQL v2)
-- Jalankan setelah schema baru dibuat (lihat: nozatasleep_schema_mysql.sql).
-- Penting: backup dulu sebelum migrasi.

USE `nozatasleep_v2`;

-- 1) Backup tabel lama (opsional, sesuaikan nama tabel lama)
-- CREATE TABLE users_legacy_backup AS SELECT * FROM legacy_db.users;
-- CREATE TABLE soundscape_legacy_backup AS SELECT * FROM legacy_db.soundscape;
-- CREATE TABLE sleepsessions_legacy_backup AS SELECT * FROM legacy_db.sleepsessions;

-- 2) Contoh migrasi users legacy:
-- Asumsi schema lama:
-- users(user_id, username, email, password, created_at)
-- Mapping:
-- user_id -> id
-- username -> name + username
-- password -> password_hash
-- created_at -> created_at/updated_at
/*
INSERT INTO users (
  id, name, username, email, password_hash, avatar_url, created_at, updated_at, deleted_at
)
SELECT
  u.user_id,
  u.username,
  u.username,
  u.email,
  u.password,
  NULL,
  COALESCE(u.created_at, UTC_TIMESTAMP(3)),
  COALESCE(u.created_at, UTC_TIMESTAMP(3)),
  NULL
FROM legacy_db.users u
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  username = VALUES(username),
  email = VALUES(email),
  password_hash = VALUES(password_hash),
  updated_at = VALUES(updated_at);
*/

-- 3) Contoh migrasi soundscape legacy:
-- Asumsi schema lama:
-- soundscape(id, name, category, duration_seconds, file_url)
/*
INSERT INTO soundscapes (id, name, category, duration_seconds, file_url, created_at)
SELECT
  s.id,
  s.name,
  COALESCE(s.category, 'nature'),
  COALESCE(s.duration_seconds, 3600),
  s.file_url,
  UTC_TIMESTAMP(3)
FROM legacy_db.soundscape s
ON DUPLICATE KEY UPDATE
  category = VALUES(category),
  duration_seconds = VALUES(duration_seconds),
  file_url = VALUES(file_url);
*/

-- 4) Contoh migrasi sesi tidur legacy:
-- Asumsi schema lama:
-- sleepsessions(id, user_id, soundscape_id, start_time, end_time, quality_score)
/*
INSERT INTO sleep_sessions (
  id,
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
)
SELECT
  ss.id,
  ss.user_id,
  ss.soundscape_id,
  ss.start_time,
  ss.end_time,
  TIMESTAMPDIFF(MINUTE, ss.start_time, ss.end_time),
  ss.quality_score,
  CASE
    WHEN ss.quality_score >= 85 THEN 'Excellent'
    WHEN ss.quality_score >= 70 THEN 'Good'
    WHEN ss.quality_score >= 55 THEN 'Fair'
    ELSE 'Poor'
  END AS quality_label,
  CASE WHEN ss.end_time IS NULL THEN 'active' ELSE 'completed' END AS status,
  0 AS woke_up_by_alarm,
  COALESCE(ss.start_time, UTC_TIMESTAMP(3)) AS created_at,
  COALESCE(ss.end_time, ss.start_time, UTC_TIMESTAMP(3)) AS updated_at
FROM legacy_db.sleepsessions ss
ON DUPLICATE KEY UPDATE
  ended_at = VALUES(ended_at),
  duration_minutes = VALUES(duration_minutes),
  quality_score = VALUES(quality_score),
  quality_label = VALUES(quality_label),
  status = VALUES(status),
  updated_at = VALUES(updated_at);
*/

-- 5) Setelah migrasi, cek gap:
-- source file: nozatasleep_schema_gap_check.sql
