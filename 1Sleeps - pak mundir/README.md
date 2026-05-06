# Sleeps - E-COMMERCE WEBSITE SETUP GUIDE

## Deskripsi Proyek
Website e-commerce penjualan Alat Tidur (Sleeps) berbasis PHP & MySQL dengan desain modern mirip Shopee.

**Fitur Utama:**
- ✅ Halaman home dengan listing produk
- ✅ Sistem autentikasi user (register/login)
- ✅ Keranjang belanja & wishlist
- ✅ Checkout & pembuatan order
- ✅ Profil user & riwayat pesanan
- ✅ Form kontak untuk mengirim pesan
- ✅ Admin dashboard dengan statistik
- ✅ Manajemen produk (CRUD)
- ✅ Manajemen pesanan & pesan masuk

---

## SETUP DATABASE

### 1. Buka phpMyAdmin
- Buka browser dan akses: http://localhost/phpmyadmin
- Login dengan username: root (password kosong)

### 2. Jalankan Script SQL
- Buka tab SQL
- Copy semua kode dari file: `/includes/database.sql`
- Paste ke phpMyAdmin dan execute (tekan tombol Go/Execute)

Script akan membuat:
- Database: `shop_db1`
- Tabel: admins, users, products, cart, wishlist, orders, messages
- Default admin: username "admin", password "admin"

### 3. Verifikasi Database
Pastikan tabel sudah dibuat dengan benar di database `shop_db1`

---

## STRUKTUR FOLDER

```
Projek pak mundir/
├── admin/                 # Halaman admin
│   ├── login.php         # Login admin
│   ├── index.php         # Dashboard admin
│   ├── manage_products.php    # Manajemen produk
│   ├── manage_orders.php      # Manajemen pesanan
│   ├── manage_messages.php    # Manajemen pesan
│   ├── logout.php        # Logout admin
│   ├── config.php        # Config admin
│   ├── admin_header.php  # Header admin
│   └── admin_footer.php  # Footer admin
│
├── user/                 # Halaman user
│   ├── login.php         # Login user
│   ├── register.php      # Register user
│   ├── logout.php        # Logout user
│   ├── index.php         # Home & product listing
│   ├── cart.php          # Halaman keranjang
│   ├── wishlist.php      # Halaman wishlist
│   ├── checkout.php      # Halaman checkout
│   ├── profile.php       # Profil & pesanan
│   ├── orders.php        # Riwayat pesanan
│   ├── contact.php       # Form kontak
│   ├── add_to_cart.php   # AJAX cart action
│   └── add_to_wishlist.php   # AJAX wishlist action
│
├── includes/             # File konfigurasi & templates
│   ├── config.php        # Koneksi database
│   ├── header.php        # Header user
│   ├── footer.php        # Footer user
│   └── database.sql      # Script SQL
│
├── assets/               # File statis
│   ├── style.css         # Stylesheet utama
│   ├── script.js         # JavaScript utama
│   └── (folder uploads diperlukan untuk gambar produk)
│
├── uploads/              # Folder gambar produk
│   └── (upload gambar di sini)
│
└── README.md            # File dokumentasi ini
```

---

## CARA MENGGUNAKAN

### Untuk User Biasa:

1. **Register Akun**
   - Buka: http://localhost/Projek%20pak%20mundir/user/register.php
   - Isi form dengan nama, email, password
   - Klik tombol "Daftar"

2. **Login**
   - Buka: http://localhost/Projek%20pak%20mundir/user/login.php
   - Masukkan email dan password yang sudah didaftar
   - Klik "Login"

3. **Belanja**
   - Lihat daftar produk di halaman home
   - Gunakan fitur search untuk mencari produk
   - Klik "Keranjang" untuk menambah produk
   - Klik hati (❤️) untuk menambah ke wishlist

4. **Checkout**
   - Buka halaman keranjang
   - Ubah jumlah produk jika diperlukan
   - Klik "Lanjut ke Checkout"
   - Isi data pengiriman dan metode pembayaran
   - Klik "Konfirmasi Pesanan"

5. **Profil & Riwayat Pesanan**
   - Buka menu user di navbar
   - Pilih "Profil Saya" atau "Pesanan Saya"
   - Lihat detail pesanan dan status pembayaran

6. **Hubungi Admin**
   - Klik "Hubungi Kami" di menu user
   - Isi form dengan pesan
   - Pesan akan diterima admin

### Untuk Admin:

1. **Login Admin**
   - Buka: http://localhost/Projek%20pak%20mundir/admin/login.php
   - Username: `admin`
   - Password: `admin`
   - Klik "Login"

2. **Dashboard Admin**
   - Lihat statistik (total produk, user, pesanan)
   - Lihat daftar pesanan terbaru
   - Akses fitur manajemen dari sidebar

3. **Manajemen Produk**
   - Buka menu "Manajemen Produk"
   - Klik "Tambah Produk Baru" untuk menambah
   - Klik "Edit" untuk mengubah produk
   - Klik "Hapus" untuk menghapus produk

4. **Manajemen Pesanan**
   - Buka menu "Manajemen Pesanan"
   - Lihat semua pesanan dari user
   - Ubah status pembayaran (Pending → Paid)
   - Klik "Detail" untuk melihat informasi lengkap

5. **Manajemen Pesan**
   - Buka menu "Pesan Masuk"
   - Lihat semua pesan dari user
   - Klik "Lihat" untuk membaca pesan lengkap
   - Klik "Balas Email" untuk membalas pesan
   - Klik "Hapus" untuk menghapus pesan

6. **Logout Admin**
   - Klik "Logout" di sidebar
   - Akan kembali ke halaman login admin

---

## DATA DUMMY

Sistem sudah dilengkapi dengan 10 produk contoh:
1. Bantal Premium 5kg - Rp 75.000
2. Selimut Goreng 2L - Rp 35.000
3. Guling Putih 1kg - Rp 14.000
4. Telur Ayam 1kg - Rp 28.000
5. Mie Instan Kuah 5 pcs - Rp 12.000
6. Garam Halus 1kg - Rp 8.000
7. Mentega 500g - Rp 45.000
8. Tepung Terigu 1kg - Rp 12.000
9. Susu Cair 1L - Rp 22.000
10. Kopi Bubuk 500g - Rp 38.000

---

## FITUR KEAMANAN

1. **Password Hashing**
   - Password user & admin di-hash menggunakan MD5
   - Tidak disimpan dalam bentuk plain text

2. **Session Management**
   - Menggunakan PHP session untuk login
   - User harus login untuk akses fitur tertentu

3. **Input Sanitization**
   - Semua input user di-sanitasi untuk mencegah SQL injection
   - Menggunakan fungsi `sanitize()` di config.php

4. **Access Control**
   - Admin hanya bisa akses admin panel
   - User hanya bisa akses user area
   - Redirect otomatis jika akses tidak sesuai

---

## TROUBLESHOOTING

### Error: "Connection failed"
- Pastikan XAMPP sudah running
- Cek username & password database di `includes/config.php`
- Pastikan database `shop_db1` sudah dibuat

### Error: "Table not found"
- Jalankan script SQL di phpMyAdmin
- Pastikan database dan tabel sudah dibuat

### Produk tidak tampil
- Pastikan minimal ada satu produk di database
- Cek folder `uploads/` sudah ada
- Import contoh produk dari script SQL

### Gambar produk tidak tampil
- Upload gambar ke folder `uploads/`
- Update nama file di database sesuai nama file

### Form tidak bisa submit
- Pastikan method POST benar di form HTML
- Cek setting PHP di php.ini (post_max_size)
- Pastikan folder `uploads/` writeable (755 permission)

---

## PANDUAN KUSTOMISASI

### Mengubah Warna
Edit file `assets/style.css`:
```css
:root {
    --primary-color: #ff9900;      /* Warna oranye utama */
    --primary-dark: #e68900;       /* Warna oranye gelap */
    --secondary-color: #ffffff;    /* Warna putih */
}
```

### Mengubah Nama Website
Edit di beberapa tempat:
1. `includes/header.php` - Ubah "Sleeps"
2. `includes/footer.php` - Ubah nama & kontak
3. Semua halaman di bagian `$page_title`

### Menambah Menu
Edit `includes/header.php` untuk navbar user
Edit `admin/admin_header.php` untuk sidebar admin

### Menambah Fitur Pembayaran
Edit file `user/checkout.php` - tambah option metode pembayaran di select

---

## TEKNOLOGI YANG DIGUNAKAN

- **Backend:** PHP 7.4+
- **Database:** MySQL 5.7+
- **Frontend:** HTML5, CSS3, Bootstrap 5
- **JavaScript:** ES6
- **Icon:** Font Awesome 6
- **HTTP Server:** Apache (XAMPP)

---

## CATATAN PENTING

1. File `.env` atau `.htaccess` tidak diperlukan untuk setup dasar
2. Folder `uploads/` harus memiliki write permission
3. Password default admin (admin/admin) HARUS diubah di production
4. Gunakan HTTPS di production environment
5. Backup database secara berkala

---

## NEXT STEPS (Opsional)

Untuk mengembangkan lebih lanjut:
1. Tambahkan fitur kategori produk
2. Implementasi payment gateway (Midtrans, GCash)
3. Tambahkan sistem rating & review
4. Implementasi email notification
5. Tambahkan analytics dashboard
6. Migrasi ke framework PHP modern (Laravel)
7. Implementasi API REST

---

## SUPPORT & DOKUMENTASI

- Font Awesome Icons: https://fontawesome.com/icons
- Bootstrap 5: https://getbootstrap.com
- PHP Official: https://www.php.net
- MySQL Official: https://www.mysql.com

---

**Created with ❤️ for Sleeps**

*Last Updated: January 2026*
