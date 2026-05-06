-- NozataSleep MySQL schema dump
-- Compatible with MySQL 8.0+

CREATE DATABASE IF NOT EXISTS `nozatasleep_v2`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `nozatasleep_v2`;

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

CREATE TABLE IF NOT EXISTS soundscapes (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL UNIQUE,
  category VARCHAR(40) NOT NULL,
  duration_seconds INT UNSIGNED NOT NULL,
  file_url TEXT NOT NULL,
  created_at DATETIME(3) NOT NULL
) ENGINE=InnoDB;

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

INSERT INTO soundscapes (name, category, duration_seconds, file_url, created_at)
VALUES
  ('Mountain Sound', 'nature', 3600, 'https://cdn.nozatasleep.local/soundscapes/mountain.mp3', UTC_TIMESTAMP(3)),
  ('Ocean Waves', 'ocean', 3600, 'https://cdn.nozatasleep.local/soundscapes/ocean-waves.mp3', UTC_TIMESTAMP(3)),
  ('Rain Sound', 'rain', 3600, 'https://cdn.nozatasleep.local/soundscapes/rain.mp3', UTC_TIMESTAMP(3)),
  ('Gentle Breeze', 'wind', 3600, 'https://cdn.nozatasleep.local/soundscapes/gentle-breeze.mp3', UTC_TIMESTAMP(3)),
  ('Waterfall', 'water', 3600, 'https://cdn.nozatasleep.local/soundscapes/waterfall.mp3', UTC_TIMESTAMP(3))
ON DUPLICATE KEY UPDATE
  category = VALUES(category),
  duration_seconds = VALUES(duration_seconds),
  file_url = VALUES(file_url);
