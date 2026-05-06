# NozataSleep Backend

Backend REST API untuk front-end NozataSleep berdasarkan flow di desain + dokumen zip (`Algoritma NozataSleep`).

## Fitur yang dicakup

- Auth: sign up, sign in, logout, get profile
- Profil: update profile, change username, delete account
- Settings: notifikasi, volume alarm, target tidur, jam bangun
- Soundscape: list, favorite, recommendation
- Sleep Session: start, ingest sensor data, stop, history, detail, active session
- Sleep Cycle Alarm: rekomendasi alarm di fase tidur ringan
- Dream Journal: CRUD catatan mimpi
- Dashboard: ringkasan kualitas tidur, streak, progress challenge, chart harian
- Feedback + contact

## Tech Stack

- Node.js `v22+`
- Express
- MySQL 8 (`mysql2`)

## Menjalankan

1. Masuk folder backend:

```bash
cd backend
```

2. Install dependency:

```bash
npm install
```

3. Buat env:

```bash
cp .env.example .env
```

4. Pastikan MySQL aktif dan credential di `.env` valid.

5. Jalankan server:

```bash
npm run dev
```

Server default di `http://localhost:8080`.

Saat pertama start, backend akan otomatis:
- membuat database `DB_NAME` (default: `nozatasleep_v2`) jika belum ada
- membuat tabel-tabel utama
- seed data soundscape default

## SQL Dump / Query Audit

- Schema dump yang dipakai backend:
  - `sql/nozatasleep_schema_mysql.sql`
- Query audit gap schema existing vs schema rancangan:
  - `sql/nozatasleep_schema_gap_check.sql`
- Template query migrasi dari DB lama:
  - `sql/nozatasleep_legacy_migration_template.sql`
- Contoh command mysqldump backup/restore:
  - `sql/sqldump_commands.md`

Jika kamu sudah punya database lama dengan struktur berbeda, disarankan:
- pakai database baru (`DB_NAME=nozatasleep_v2`) untuk backend ini, atau
- jalankan audit query dulu lalu migrasikan tabel yang berbeda.

## Endpoint utama

### Public

- `GET /health`
- `POST /api/auth/signup`
- `POST /api/auth/signin`
- `GET /api/soundscapes`

### Butuh Bearer Token

- `POST /api/auth/logout`
- `GET /api/auth/me`
- `GET/PATCH/DELETE /api/profile`
- `PATCH /api/profile/username`
- `GET/PATCH /api/settings`
- `GET /api/soundscapes/recommended`
- `POST /api/soundscapes/:id/favorite`
- `POST /api/sleep-sessions/start`
- `GET /api/sleep-sessions/active`
- `POST /api/sleep-sessions/:id/sensor-samples`
- `POST /api/sleep-sessions/:id/stop`
- `GET /api/sleep-sessions/history`
- `GET /api/sleep-sessions/:id`
- `POST /api/alarm/recommendation`
- `GET/POST /api/journal`
- `PATCH/DELETE /api/journal/:id`
- `GET /api/dashboard`
- `POST /api/feedback`
- `POST /api/contact`

## Format auth

Header:

```http
Authorization: Bearer <token>
```

Token didapat dari response `signup` / `signin`.

## Contoh request ringkas

### 1) Sign up

```http
POST /api/auth/signup
Content-Type: application/json

{
  "name": "Hikam",
  "username": "hikam",
  "email": "hikam@example.com",
  "password": "nozata123"
}
```

### 2) Start sleep session

```http
POST /api/sleep-sessions/start
Authorization: Bearer <token>
Content-Type: application/json

{
  "soundscapeId": 1
}
```

### 3) Kirim sensor samples

```http
POST /api/sleep-sessions/1/sensor-samples
Authorization: Bearer <token>
Content-Type: application/json

{
  "samples": [
    {
      "movementLevel": 0.22,
      "noiseLevel": 0.11,
      "heartRate": 67,
      "temperature": 28.1,
      "batteryLevel": 69,
      "capturedAt": "2026-03-05T22:31:00.000Z"
    }
  ]
}
```

### 4) Stop session

```http
POST /api/sleep-sessions/1/stop
Authorization: Bearer <token>
Content-Type: application/json

{
  "wokeUpByAlarm": true
}
```
