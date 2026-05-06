# INSTALLATION & SETUP INSTRUCTIONS - Sleeps

## 📋 PREREQUISITES

Before installing, make sure you have:
- ✅ XAMPP installed (PHP 7.4+)
- ✅ Apache running
- ✅ MySQL running
- ✅ All project files downloaded/created

## 🔧 STEP-BY-STEP INSTALLATION

### STEP 1: Verify Project Location
```
✓ Check that files are in: C:\xampp\htdocs\Projek pak mundir\
✓ Verify folder structure matches FILE_STRUCTURE.md
✓ Confirm uploads/ folder exists (create if missing)
```

### STEP 2: Start Services
```
1. Open XAMPP Control Panel
2. Start Apache (should show green)
3. Start MySQL (should show green)
4. Verify in browser: http://localhost/phpmyadmin
```

### STEP 3: Setup Database

**Option A: Using phpMyAdmin (Manual)**
```
1. Open http://localhost/phpmyadmin
2. Login (Username: root, Password: leave blank)
3. Click "Databases" tab
4. Create new database: "shop_db1"
5. Select shop_db1 database
6. Click "SQL" tab
7. Copy content from: includes/database.sql
8. Paste in the SQL textarea
9. Click "Go" or "Execute"
10. Wait for success message
```

**Option B: Using Auto Installer (Recommended)**
```
1. Open: http://localhost/Projek%20pak%20pundir/install.php
2. Wait for installation to complete
3. Should see success messages
4. Database will be created automatically
```

**Option C: Via MySQL Command Line**
```bash
# Open MySQL Command Prompt (from XAMPP)
mysql -u root -p
# Leave password empty, just press Enter

# Then paste contents of includes/database.sql
```

### STEP 4: Verify Database Setup
```
1. Open http://localhost/phpmyadmin
2. Check that database "shop_db1" exists
3. Check that all 7 tables exist:
   ✓ admins
   ✓ users
   ✓ products
   ✓ cart
   ✓ wishlist
   ✓ orders
   ✓ messages
4. Verify sample data exists (10 products, 1 admin)
```

### STEP 5: Test Database Connection
```
1. Open: http://localhost/Projek%20pak%20mundir/
2. Should redirect to login page
3. If error: "Connection failed"
   → Check MySQL is running
   → Check database.sql was executed
   → Check DB credentials in includes/config.php
```

## ✅ TESTING THE APPLICATION

### Test User Registration & Login
```
1. Go to: http://localhost/Projek%20pak%20mundir/user/register.php
2. Fill in form:
   - Name: Test User
   - Email: test@example.com
   - Password: password123
   - Confirm: password123
3. Click "Daftar"
4. Should show success message
5. Should redirect to login
6. Login with credentials
7. Should see home page with products
```

### Test Product Features
```
1. On home page, test:
   ✓ Product grid displays 4 columns
   ✓ Each product shows: name, price, description
   ✓ "Keranjang" button works (add to cart)
   ✓ Heart icon works (add to wishlist)
   ✓ Search box filters products
```

### Test Shopping Cart
```
1. Add 2-3 products to cart
2. Go to Keranjang (shopping cart)
3. Verify:
   ✓ Products display correctly
   ✓ Can change quantity (+/- buttons)
   ✓ Can remove items
   ✓ Total price updates
   ✓ "Lanjut ke Checkout" button visible
```

### Test Wishlist
```
1. Add products to wishlist (heart icon)
2. Go to Wishlist menu
3. Verify:
   ✓ Products display in grid
   ✓ Can add wishlist items to cart
   ✓ Can remove from wishlist
```

### Test Checkout & Orders
```
1. Add products to cart
2. Click "Lanjut ke Checkout"
3. Fill checkout form:
   - Name: John Doe
   - Phone: 08123456789
   - Email: john@example.com
   - Address: Jl. Example 123
   - Payment: Choose any method
4. Click "Konfirmasi Pesanan"
5. Should see success message
6. Check "Pesanan Saya" to verify order was created
```

### Test Admin Features
```
1. Go to: http://localhost/Projek%20pak%20mundir/admin/login.php
2. Login:
   - Username: admin
   - Password: admin
3. Verify dashboard shows:
   ✓ Total products (should be 10)
   ✓ Total users (1+)
   ✓ Total orders
   ✓ Pending payments
4. Test each menu:
   ✓ Manajemen Produk → Add/Edit/Delete
   ✓ Manajemen Pesanan → View & update status
   ✓ Pesan Masuk → View messages
```

## 🐛 TROUBLESHOOTING

### Error: "Connection failed"
**Solution:**
```
1. Check MySQL is running (green in XAMPP)
2. Open http://localhost/phpmyadmin (should work)
3. Check DB credentials in includes/config.php
4. Default: localhost, root, (empty password)
```

### Error: "Table 'shop_db1' doesn't exist"
**Solution:**
```
1. Open phpMyAdmin
2. Check database "shop_db1" is listed
3. If missing: Create database manually OR run database.sql
4. Run database.sql again to create tables
```

### Error: "Access denied for user 'root'"
**Solution:**
```
1. Make sure MySQL is running
2. Check phpMyAdmin works: http://localhost/phpmyadmin
3. Your MySQL password might not be empty
4. Update includes/config.php:
   define('DB_PASS', 'your_password_here');
```

### Products not showing
**Solution:**
```
1. Check database has product data
2. Open phpMyAdmin → shop_db1 → products table
3. Should have 10 rows
4. If empty: Run database.sql again
```

### Images not loading
**Solution:**
```
1. Check uploads/ folder exists
2. Check folder permissions (should be 755 or 777)
3. Place images in uploads/ folder
4. Update image filename in database if needed
```

### Login not working
**Solution:**
```
1. For user login: Make sure you registered first
2. For admin: Use username "admin" and password "admin"
3. Check database connection: include/config.php
4. Clear browser cookies/cache and try again
```

### Cart/Wishlist not working
**Solution:**
```
1. Make sure you're logged in
2. Check browser console for JavaScript errors
3. Check MySQL connection (users table should exist)
4. Clear browser cache and refresh
```

## 🔐 INITIAL SECURITY SETUP

After installation, do these security tasks:

### 1. Change Admin Password
```php
// In phpMyAdmin:
// Database: shop_db1, Table: admins
// Update the password field with new MD5 hash
// Or use your own MD5 generator online
```

### 2. Secure File Permissions
```bash
# If you have access to server terminal:
chmod 755 uploads/
chmod 644 includes/config.php
chmod 644 assets/style.css
```

### 3. Backup Database
```
1. Open phpMyAdmin
2. Select database "shop_db1"
3. Click "Export" tab
4. Click "Go" to download SQL backup
5. Save to safe location
```

## 📊 TESTING CHECKLIST

After installation, verify:

- [ ] Database created (shop_db1)
- [ ] All 7 tables exist
- [ ] Sample data loaded (10 products)
- [ ] User registration works
- [ ] User login works
- [ ] Home page shows products
- [ ] Product search works
- [ ] Add to cart works
- [ ] Add to wishlist works
- [ ] Cart page displays items
- [ ] Checkout form appears
- [ ] Orders saved in database
- [ ] Admin login works
- [ ] Admin dashboard shows stats
- [ ] Can add new product
- [ ] Can edit product
- [ ] Can delete product
- [ ] Can update order status
- [ ] Can view messages
- [ ] Contact form works
- [ ] All links work
- [ ] Responsive on mobile (open DevTools, toggle device toolbar)

## 🚀 POST-INSTALLATION

### 1. Create Admin Backup Credentials
```
Store safely:
- Username: admin
- Password: [your chosen password - MD5 hashed]
- Email: [admin email]
```

### 2. Customize Website
```
Edit these files to personalize:
- includes/header.php → Website name & links
- includes/footer.php → Contact info
- assets/style.css → Colors & fonts
- admin/index.php → Dashboard title
```

### 3. Upload Product Images
```
1. Prepare product images (JPG or PNG)
2. Optimize for web (compress)
3. Upload to uploads/ folder
4. Update filename in database
```

### 4. Setup Email (Optional)
```
For production, add:
1. Email notifications on order placed
2. Email on payment confirmation
3. Admin email for new messages
(Requires mail configuration in PHP)
```

### 5. Configure Payment Methods
```
Edit user/checkout.php to add:
- Payment gateway integration
- Invoice/receipt generation
- Automatic confirmation emails
```

## 📞 COMMON QUESTIONS

**Q: Where do I upload product images?**
A: Create a folder called "uploads" and upload images there

**Q: How do I change the color scheme?**
A: Edit the CSS variables in assets/style.css (top of file)

**Q: Can I use different payment methods?**
A: Yes, edit the select options in user/checkout.php

**Q: How do I backup my database?**
A: Use phpMyAdmin Export feature under "Export" tab

**Q: Can I add more products via admin?**
A: Yes, go to Admin → Manajemen Produk → Tambah Produk

**Q: How do I view customer messages?**
A: Admin → Pesan Masuk (shows all messages)

**Q: What's the default admin login?**
A: Username: admin, Password: admin (CHANGE THIS!)

## ✨ YOU'RE ALL SET!

Your Sleeps e-commerce website is now installed and ready to use.

**Next Steps:**
1. ✅ Test all features thoroughly
2. ✅ Customize colors and branding
3. ✅ Add your real product data
4. ✅ Change admin password
5. ✅ Setup payment gateway
6. ✅ Configure email notifications
7. ✅ Deploy to production server

---

**For detailed documentation:** See README.md
**For quick reference:** See QUICKSTART.md
**For file structure:** See FILE_STRUCTURE.md

Happy coding! 🎉
