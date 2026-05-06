# PANDUAN QUICK START - Sleeps

## ⚡ SETUP CEPAT (5 Menit)

### Step 1: Persiapan Database
1. Buka: http://localhost/phpmyadmin
2. Login (username: root, password: kosong)
3. Buat database baru: `shop_db1`
4. Buka tab SQL
5. Copy-paste isi file: `includes/database.sql`
6. Klik Execute

✅ Database siap!

### Step 2: Verifikasi File & Folder
Pastikan sudah ada folder:
- ✓ admin/
- ✓ user/
- ✓ includes/
- ✓ assets/
- ✓ uploads/

✅ Struktur folder benar!

### Step 3: Akses Website

**Untuk User Baru:**
```
http://localhost/Projek%20pak%20mundir/user/register.php
```
- Buat akun baru
- Isi nama, email, password
- Klik Daftar

**Untuk Admin:**
```
http://localhost/Projek%20pak%20mundir/admin/login.php
```
- Username: `admin`
- Password: `admin`
- Klik Login

✅ Siap!

---

## 🧪 TEST FLOW

### Flow User:
1. Register akun baru
2. Login dengan akun baru
3. Cari produk di home
4. Tambah ke keranjang
5. Tambah ke wishlist
6. Lihat keranjang
7. Checkout & buat pesanan
8. Lihat pesanan di profil
9. Hubungi admin via form kontak

### Flow Admin:
1. Login admin (admin/admin)
2. Lihat dashboard & statistik
3. Kelola produk (tambah/edit/hapus)
4. Lihat semua pesanan
5. Update status pembayaran
6. Lihat & respon pesan masuk

---

## 🎨 DESIGN NOTES

**Warna Utama:**
- Primary: #ff9900 (Orange Shopee)
- Secondary: #ffffff (White)
- Text: #333333 (Dark Gray)
- Border: #eeeeee (Light Gray)

**Komponen Key:**
- Navbar dengan logo & user menu
- Product card grid responsif
- Shopping cart sticky summary
- Modern form styling
- Admin dashboard cards
- Responsive tables

---

## 📱 RESPONSIVE DESIGN

✅ Desktop (1200px+)
✅ Tablet (768px - 1199px)
✅ Mobile (< 768px)

Semua halaman sudah responsive dengan Bootstrap 5

---

## 🔐 SECURITY FEATURES

✓ Password hashing (MD5)
✓ Session management
✓ Input sanitization
✓ SQL injection prevention
✓ Access control (user/admin)

---

## 📦 FILE PENTING

| File | Fungsi |
|------|--------|
| includes/config.php | Koneksi database & helper functions |
| includes/database.sql | Script membuat database |
| assets/style.css | Stylesheet utama (1000+ lines) |
| user/login.php | Login user |
| admin/login.php | Login admin |
| admin/index.php | Dashboard admin |

---

## ⚙️ KONFIGURASI DATABASE

File: `includes/config.php`

```php
define('DB_HOST', 'localhost');     // Server
define('DB_USER', 'root');          // Username
define('DB_PASS', '');              // Password
define('DB_NAME', 'shop_db1');      // Database name
```

**Jika MySQL berbeda, edit di sini**

---

## 🚀 PRODUCTION TIPS

1. ⚠️ Ubah password admin dari "admin"
2. 🔒 Gunakan HTTPS di production
3. 📧 Setup email untuk notifikasi
4. 💾 Backup database reGulingrly
5. 🛡️ Gunakan prepared statements untuk query
6. 🚫 Disable debug mode
7. 📝 Setup logging & monitoring

---

## 📞 TESTING CREDENTIALS

**User Demo:**
- Email: bisa dibuat di register
- Password: sesuai yang didaftar

**Admin Demo:**
- Username: `admin`
- Password: `admin`

---

## ❓ FAQ

**Q: Gambar produk tidak tampil?**
A: Upload gambar ke folder `uploads/` dulu

**Q: Lupa password admin?**
A: Edit langsung di database atau modifikasi file

**Q: Berapa limit upload file?**
A: Default 2MB (edit di php.ini jika perlu)

**Q: Bisa pakai database selain MySQL?**
A: Perlu modifikasi kode untuk PostgreSQL/MongoDB

---

## 📚 DOKUMENTASI LENGKAP

Baca file `README.md` untuk dokumentasi lengkap

---

**Happy Coding! 🎉**
