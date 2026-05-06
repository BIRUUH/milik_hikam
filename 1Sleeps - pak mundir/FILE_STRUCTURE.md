# FILE STRUCTURE - Sleeps

```
c:\xampp\htdocs\Projek pak mundir\
│
├── 📄 INDEX.PHP (Root redirect ke user login)
├── 📄 INSTALL.PHP (Database auto-installer)
├── 📄 README.MD (Dokumentasi lengkap - 300+ baris)
├── 📄 QUICKSTART.MD (Setup cepat 5 menit)
├── 📄 PROJECT_SUMMARY.TXT (Ringkasan project)
│
├── 📂 ADMIN/ (Admin Panel)
│   ├── 📄 login.php (Admin login page)
│   ├── 📄 index.php (Dashboard - statistik & grafik)
│   ├── 📄 manage_products.php (CRUD produk - modal form)
│   ├── 📄 manage_orders.php (Order list - update status pembayaran)
│   ├── 📄 manage_messages.php (Pesan masuk dari user)
│   ├── 📄 logout.php (Logout & session destroy)
│   ├── 📄 config.php (Include shared config)
│   ├── 📄 admin_header.php (Admin navbar & sidebar)
│   └── 📄 admin_footer.php (Admin footer)
│
├── 📂 USER/ (User Area - Customer)
│   ├── 📄 login.php (User login - design mirip Shopee)
│   ├── 📄 register.php (User registration - validation)
│   ├── 📄 logout.php (Logout user)
│   ├── 📄 index.php (Home - product list dengan search)
│   ├── 📄 cart.php (Shopping cart - edit qty, remove)
│   ├── 📄 wishlist.php (Wishlist management)
│   ├── 📄 checkout.php (Order form - data & metode pembayaran)
│   ├── 📄 profile.php (User profile & settings)
│   ├── 📄 orders.php (Order history & tracking)
│   ├── 📄 contact.php (Contact form - hubungi admin)
│   ├── 📄 add_to_cart.php (AJAX endpoint - tambah cart)
│   └── 📄 add_to_wishlist.php (AJAX endpoint - toggle wishlist)
│
├── 📂 INCLUDES/ (Shared Components & Configuration)
│   ├── 📄 config.php (Database connection)
│   │   ├── MySQL connection setup
│   │   ├── Session management
│   │   ├── Password hashing functions
│   │   ├── Input sanitization
│   │   ├── Helper functions
│   │   └── Constants (BASE_URL, UPLOAD_DIR)
│   │
│   ├── 📄 header.php (Navigation bar)
│   │   ├── Logo & branding
│   │   ├── Product search box
│   │   ├── User menu (login/logout/profile)
│   │   ├── Cart & Wishlist badges
│   │   ├── Responsive navbar
│   │   └── Bootstrap 5 integrated
│   │
│   ├── 📄 footer.php (Footer)
│   │   ├── Company info
│   │   ├── Links section
│   │   ├── Contact information
│   │   ├── Social media (optional)
│   │   └── Bootstrap integration
│   │
│   └── 📄 database.sql (Database schema - DDL)
│       ├── CREATE DATABASE shop_db1
│       ├── CREATE TABLE admins
│       ├── CREATE TABLE users
│       ├── CREATE TABLE products
│       ├── CREATE TABLE cart
│       ├── CREATE TABLE wishlist
│       ├── CREATE TABLE orders
│       ├── CREATE TABLE messages
│       ├── INSERT admin sample
│       └── INSERT 10 product samples
│
├── 📂 ASSETS/ (Static Files - CSS, JS, etc)
│   ├── 📄 style.css (Main stylesheet - 1000+ lines)
│   │   ├── CSS Variables (colors, sizes)
│   │   ├── Navigation styling
│   │   ├── Hero section
│   │   ├── Product cards (grid layout)
│   │   ├── Auth pages layout
│   │   ├── Form styling
│   │   ├── Cart page layout
│   │   ├── Checkout page styling
│   │   ├── Profile page styling
│   │   ├── Admin dashboard styling
│   │   ├── Admin tables styling
│   │   ├── Responsive breakpoints (mobile, tablet)
│   │   ├── Utility classes
│   │   ├── Footer styling
│   │   └── Animations & transitions
│   │
│   ├── 📄 script.js (JavaScript utilities - 200+ lines)
│   │   ├── Add to cart function (AJAX)
│   │   ├── Add to wishlist function (AJAX)
│   │   ├── Cart count updater
│   │   ├── Alert system
│   │   ├── Email validation
│   │   ├── Phone validation
│   │   ├── Currency formatting
│   │   ├── Total price calculator
│   │   └── Debounce utility
│   │
│   └── 📁 fonts/ (Font Awesome icons via CDN)
│
└── 📂 UPLOADS/ (Product images folder)
    └── (Upload gambar produk di sini)

════════════════════════════════════════════════════════════════════

## FILE RELATIONSHIPS

### Database Layer
- config.php ←→ database.sql (schema definition)
- All PHP files ←→ config.php (DB connection)

### Frontend (User Side)
- header.php ← included di semua user pages
- footer.php ← included di semua pages
- style.css ← linked di semua pages (external)
- script.js ← linked di semua pages (external)

### Frontend (Admin Side)
- admin_header.php ← included di semua admin pages
- admin_footer.php ← included di semua admin pages
- style.css ← reused dari assets (same file)

### Business Logic
- User pages → CRUD operations via includes/config.php
- Admin pages → CRUD operations via includes/config.php
- AJAX calls → add_to_cart.php, add_to_wishlist.php

════════════════════════════════════════════════════════════════════

## KEY FILE SIZES (Estimated)

├── config.php ..................... ~400 lines
├── database.sql ................... ~80 lines
├── header.php ..................... ~80 lines
├── footer.php ..................... ~40 lines
├── style.css ...................... ~1000 lines
├── script.js ...................... ~200 lines
├── login.php (user) ............... ~80 lines
├── register.php ................... ~120 lines
├── index.php (user) ............... ~60 lines
├── cart.php ....................... ~100 lines
├── checkout.php ................... ~150 lines
├── admin/index.php ................ ~100 lines
├── admin/manage_products.php ...... ~180 lines
├── admin/manage_orders.php ........ ~150 lines
└── admin/manage_messages.php ...... ~140 lines

Total: ~5000 lines of code

════════════════════════════════════════════════════════════════════

## CONFIGURATION FILES

### Main Config (includes/config.php)
```php
// Database
DB_HOST = 'localhost'
DB_USER = 'root'
DB_PASS = ''
DB_NAME = 'shop_db1'

// Constants
BASE_URL = 'http://localhost/Projek%20pak%20mundir/'
UPLOAD_DIR = '/uploads/'

// Functions
hashPassword()
verifyPassword()
sanitize()
isUserLoggedIn()
isAdminLoggedIn()
```

### Database Config (database.sql)
- Database name: shop_db1
- Charset: utf8mb4
- Engine: InnoDB
- 7 tables with relationships

════════════════════════════════════════════════════════════════════

## DEPLOYMENT CHECKLIST

□ Copy all files to web server
□ Create database & run database.sql
□ Create uploads/ folder with write permission
□ Update DB credentials in includes/config.php
□ Change admin password
□ Set BASE_URL to production domain
□ Disable error display in production
□ Setup HTTPS certificate
□ Configure email notifications
□ Backup database before launch
□ Test all functionality
□ Monitor error logs

════════════════════════════════════════════════════════════════════
