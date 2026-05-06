-- Jalankan di MySQL 8.0+
-- Tujuan: cek gap antara schema existing vs schema rencana NozataSleep.

SET @target_schema = DATABASE();

-- 1) Missing table
WITH required_tables AS (
  SELECT 'users' AS table_name UNION ALL
  SELECT 'settings' UNION ALL
  SELECT 'soundscapes' UNION ALL
  SELECT 'user_soundscape_preferences' UNION ALL
  SELECT 'sleep_sessions' UNION ALL
  SELECT 'sensor_samples' UNION ALL
  SELECT 'notes' UNION ALL
  SELECT 'feedbacks' UNION ALL
  SELECT 'contact_messages' UNION ALL
  SELECT 'auth_tokens'
)
SELECT rt.table_name AS missing_table
FROM required_tables rt
LEFT JOIN information_schema.tables t
  ON t.table_schema = @target_schema
 AND t.table_name = rt.table_name
WHERE t.table_name IS NULL
ORDER BY rt.table_name;

-- 2) Missing column
WITH required_columns AS (
  SELECT 'users' AS table_name, 'id' AS column_name UNION ALL
  SELECT 'users', 'name' UNION ALL
  SELECT 'users', 'username' UNION ALL
  SELECT 'users', 'email' UNION ALL
  SELECT 'users', 'password_hash' UNION ALL
  SELECT 'users', 'avatar_url' UNION ALL
  SELECT 'users', 'created_at' UNION ALL
  SELECT 'users', 'updated_at' UNION ALL
  SELECT 'users', 'deleted_at' UNION ALL

  SELECT 'settings', 'id' UNION ALL
  SELECT 'settings', 'user_id' UNION ALL
  SELECT 'settings', 'notifications_enabled' UNION ALL
  SELECT 'settings', 'theme' UNION ALL
  SELECT 'settings', 'alarm_volume' UNION ALL
  SELECT 'settings', 'preferred_bedtime' UNION ALL
  SELECT 'settings', 'wake_window_start' UNION ALL
  SELECT 'settings', 'wake_window_end' UNION ALL
  SELECT 'settings', 'target_sleep_hours' UNION ALL
  SELECT 'settings', 'created_at' UNION ALL
  SELECT 'settings', 'updated_at' UNION ALL

  SELECT 'soundscapes', 'id' UNION ALL
  SELECT 'soundscapes', 'name' UNION ALL
  SELECT 'soundscapes', 'category' UNION ALL
  SELECT 'soundscapes', 'duration_seconds' UNION ALL
  SELECT 'soundscapes', 'file_url' UNION ALL
  SELECT 'soundscapes', 'created_at' UNION ALL

  SELECT 'user_soundscape_preferences', 'id' UNION ALL
  SELECT 'user_soundscape_preferences', 'user_id' UNION ALL
  SELECT 'user_soundscape_preferences', 'soundscape_id' UNION ALL
  SELECT 'user_soundscape_preferences', 'use_count' UNION ALL
  SELECT 'user_soundscape_preferences', 'last_used_at' UNION ALL
  SELECT 'user_soundscape_preferences', 'is_favorite' UNION ALL
  SELECT 'user_soundscape_preferences', 'created_at' UNION ALL
  SELECT 'user_soundscape_preferences', 'updated_at' UNION ALL

  SELECT 'sleep_sessions', 'id' UNION ALL
  SELECT 'sleep_sessions', 'user_id' UNION ALL
  SELECT 'sleep_sessions', 'soundscape_id' UNION ALL
  SELECT 'sleep_sessions', 'started_at' UNION ALL
  SELECT 'sleep_sessions', 'ended_at' UNION ALL
  SELECT 'sleep_sessions', 'duration_minutes' UNION ALL
  SELECT 'sleep_sessions', 'quality_score' UNION ALL
  SELECT 'sleep_sessions', 'quality_label' UNION ALL
  SELECT 'sleep_sessions', 'status' UNION ALL
  SELECT 'sleep_sessions', 'woke_up_by_alarm' UNION ALL
  SELECT 'sleep_sessions', 'created_at' UNION ALL
  SELECT 'sleep_sessions', 'updated_at' UNION ALL

  SELECT 'sensor_samples', 'id' UNION ALL
  SELECT 'sensor_samples', 'session_id' UNION ALL
  SELECT 'sensor_samples', 'captured_at' UNION ALL
  SELECT 'sensor_samples', 'movement_level' UNION ALL
  SELECT 'sensor_samples', 'noise_level' UNION ALL
  SELECT 'sensor_samples', 'heart_rate' UNION ALL
  SELECT 'sensor_samples', 'temperature' UNION ALL
  SELECT 'sensor_samples', 'battery_level' UNION ALL
  SELECT 'sensor_samples', 'created_at' UNION ALL

  SELECT 'notes', 'id' UNION ALL
  SELECT 'notes', 'user_id' UNION ALL
  SELECT 'notes', 'sleep_session_id' UNION ALL
  SELECT 'notes', 'title' UNION ALL
  SELECT 'notes', 'dream_text' UNION ALL
  SELECT 'notes', 'mood' UNION ALL
  SELECT 'notes', 'voice_note_url' UNION ALL
  SELECT 'notes', 'woke_up_at' UNION ALL
  SELECT 'notes', 'created_at' UNION ALL
  SELECT 'notes', 'updated_at' UNION ALL

  SELECT 'feedbacks', 'id' UNION ALL
  SELECT 'feedbacks', 'user_id' UNION ALL
  SELECT 'feedbacks', 'message' UNION ALL
  SELECT 'feedbacks', 'rating' UNION ALL
  SELECT 'feedbacks', 'created_at' UNION ALL

  SELECT 'contact_messages', 'id' UNION ALL
  SELECT 'contact_messages', 'user_id' UNION ALL
  SELECT 'contact_messages', 'subject' UNION ALL
  SELECT 'contact_messages', 'message' UNION ALL
  SELECT 'contact_messages', 'created_at' UNION ALL

  SELECT 'auth_tokens', 'id' UNION ALL
  SELECT 'auth_tokens', 'user_id' UNION ALL
  SELECT 'auth_tokens', 'token' UNION ALL
  SELECT 'auth_tokens', 'created_at' UNION ALL
  SELECT 'auth_tokens', 'expires_at' UNION ALL
  SELECT 'auth_tokens', 'revoked_at'
)
SELECT
  rc.table_name,
  rc.column_name AS missing_column
FROM required_columns rc
LEFT JOIN information_schema.columns c
  ON c.table_schema = @target_schema
 AND c.table_name = rc.table_name
 AND c.column_name = rc.column_name
WHERE c.column_name IS NULL
ORDER BY rc.table_name, rc.column_name;

-- 3) Extra column (kolom existing yang tidak ada di design backend ini)
WITH required_columns AS (
  SELECT 'users' AS table_name, 'id' AS column_name UNION ALL
  SELECT 'users', 'name' UNION ALL
  SELECT 'users', 'username' UNION ALL
  SELECT 'users', 'email' UNION ALL
  SELECT 'users', 'password_hash' UNION ALL
  SELECT 'users', 'avatar_url' UNION ALL
  SELECT 'users', 'created_at' UNION ALL
  SELECT 'users', 'updated_at' UNION ALL
  SELECT 'users', 'deleted_at' UNION ALL
  SELECT 'settings', 'id' UNION ALL
  SELECT 'settings', 'user_id' UNION ALL
  SELECT 'settings', 'notifications_enabled' UNION ALL
  SELECT 'settings', 'theme' UNION ALL
  SELECT 'settings', 'alarm_volume' UNION ALL
  SELECT 'settings', 'preferred_bedtime' UNION ALL
  SELECT 'settings', 'wake_window_start' UNION ALL
  SELECT 'settings', 'wake_window_end' UNION ALL
  SELECT 'settings', 'target_sleep_hours' UNION ALL
  SELECT 'settings', 'created_at' UNION ALL
  SELECT 'settings', 'updated_at' UNION ALL
  SELECT 'soundscapes', 'id' UNION ALL
  SELECT 'soundscapes', 'name' UNION ALL
  SELECT 'soundscapes', 'category' UNION ALL
  SELECT 'soundscapes', 'duration_seconds' UNION ALL
  SELECT 'soundscapes', 'file_url' UNION ALL
  SELECT 'soundscapes', 'created_at' UNION ALL
  SELECT 'user_soundscape_preferences', 'id' UNION ALL
  SELECT 'user_soundscape_preferences', 'user_id' UNION ALL
  SELECT 'user_soundscape_preferences', 'soundscape_id' UNION ALL
  SELECT 'user_soundscape_preferences', 'use_count' UNION ALL
  SELECT 'user_soundscape_preferences', 'last_used_at' UNION ALL
  SELECT 'user_soundscape_preferences', 'is_favorite' UNION ALL
  SELECT 'user_soundscape_preferences', 'created_at' UNION ALL
  SELECT 'user_soundscape_preferences', 'updated_at' UNION ALL
  SELECT 'sleep_sessions', 'id' UNION ALL
  SELECT 'sleep_sessions', 'user_id' UNION ALL
  SELECT 'sleep_sessions', 'soundscape_id' UNION ALL
  SELECT 'sleep_sessions', 'started_at' UNION ALL
  SELECT 'sleep_sessions', 'ended_at' UNION ALL
  SELECT 'sleep_sessions', 'duration_minutes' UNION ALL
  SELECT 'sleep_sessions', 'quality_score' UNION ALL
  SELECT 'sleep_sessions', 'quality_label' UNION ALL
  SELECT 'sleep_sessions', 'status' UNION ALL
  SELECT 'sleep_sessions', 'woke_up_by_alarm' UNION ALL
  SELECT 'sleep_sessions', 'created_at' UNION ALL
  SELECT 'sleep_sessions', 'updated_at' UNION ALL
  SELECT 'sensor_samples', 'id' UNION ALL
  SELECT 'sensor_samples', 'session_id' UNION ALL
  SELECT 'sensor_samples', 'captured_at' UNION ALL
  SELECT 'sensor_samples', 'movement_level' UNION ALL
  SELECT 'sensor_samples', 'noise_level' UNION ALL
  SELECT 'sensor_samples', 'heart_rate' UNION ALL
  SELECT 'sensor_samples', 'temperature' UNION ALL
  SELECT 'sensor_samples', 'battery_level' UNION ALL
  SELECT 'sensor_samples', 'created_at' UNION ALL
  SELECT 'notes', 'id' UNION ALL
  SELECT 'notes', 'user_id' UNION ALL
  SELECT 'notes', 'sleep_session_id' UNION ALL
  SELECT 'notes', 'title' UNION ALL
  SELECT 'notes', 'dream_text' UNION ALL
  SELECT 'notes', 'mood' UNION ALL
  SELECT 'notes', 'voice_note_url' UNION ALL
  SELECT 'notes', 'woke_up_at' UNION ALL
  SELECT 'notes', 'created_at' UNION ALL
  SELECT 'notes', 'updated_at' UNION ALL
  SELECT 'feedbacks', 'id' UNION ALL
  SELECT 'feedbacks', 'user_id' UNION ALL
  SELECT 'feedbacks', 'message' UNION ALL
  SELECT 'feedbacks', 'rating' UNION ALL
  SELECT 'feedbacks', 'created_at' UNION ALL
  SELECT 'contact_messages', 'id' UNION ALL
  SELECT 'contact_messages', 'user_id' UNION ALL
  SELECT 'contact_messages', 'subject' UNION ALL
  SELECT 'contact_messages', 'message' UNION ALL
  SELECT 'contact_messages', 'created_at' UNION ALL
  SELECT 'auth_tokens', 'id' UNION ALL
  SELECT 'auth_tokens', 'user_id' UNION ALL
  SELECT 'auth_tokens', 'token' UNION ALL
  SELECT 'auth_tokens', 'created_at' UNION ALL
  SELECT 'auth_tokens', 'expires_at' UNION ALL
  SELECT 'auth_tokens', 'revoked_at'
)
SELECT
  c.table_name,
  c.column_name AS extra_column
FROM information_schema.columns c
LEFT JOIN required_columns rc
  ON rc.table_name = c.table_name
 AND rc.column_name = c.column_name
WHERE c.table_schema = @target_schema
  AND c.table_name IN (
    'users','settings','soundscapes','user_soundscape_preferences',
    'sleep_sessions','sensor_samples','notes','feedbacks',
    'contact_messages','auth_tokens'
  )
  AND rc.column_name IS NULL
ORDER BY c.table_name, c.ordinal_position;
