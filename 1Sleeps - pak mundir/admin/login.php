<?php
include '../includes/config.php';

if (isAdminLoggedIn()) {
    redirect(BASE_URL . 'admin/');
}

$error = '';

if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $name = trim(sanitize($_POST['name'])); // username boleh disanitize
    $password = $_POST['password'];         // PASSWORD JANGAN disanitize
    
    if (empty($name) || empty($password)) {
        $error = 'Username dan password harus diisi!';
    } else {
        $query = "SELECT * FROM admins WHERE name = '$name' LIMIT 1";
        $result = $conn->query($query);

        // Bootstrap admin default jika tabel kosong/akun admin belum ada
        if ($name === 'admin' && $result && $result->num_rows === 0) {
            $default_hash = password_hash('admin', PASSWORD_DEFAULT);
            $conn->query("INSERT INTO admins (name, password) VALUES ('admin', '$default_hash')");
            $result = $conn->query($query);
        }
        
        if ($result->num_rows > 0) {
            $admin = $result->fetch_assoc();
            $stored_password = $admin['password'];
            $is_valid_password = false;

            if (password_verify($password, $stored_password)) {
                $is_valid_password = true;
            } elseif ($stored_password === md5($password) || $stored_password === $password) {
                $is_valid_password = true;
                $new_hash = password_hash($password, PASSWORD_DEFAULT);
                $conn->query("UPDATE admins SET password = '$new_hash' WHERE id = {$admin['id']}");
            }

            if ($is_valid_password) {
                $_SESSION['admin_id'] = $admin['id'];
                $_SESSION['admin_name'] = $admin['name'];
                redirect(BASE_URL . 'admin/');
            } else {
                $error = 'Password salah!';
            }

        } else {
            $error = 'Admin tidak ditemukan!';
        }
    }
}

$page_title = 'Admin Login - Sleeps';
?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?php echo $page_title; ?></title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="<?php echo BASE_URL; ?>assets/style.css">
</head>
<body>
    <div class="auth-container">
        <!-- Left Side -->
        <div class="auth-left">
            <div class="auth-left-content">
                <h1><i class="fas fa-cogs"></i> Admin Panel</h1>
                <p>Sleeps - Sistem Manajemen</p>
                <ul>
                    <li><i class="fas fa-check-circle"></i> Kelola produk dengan mudah</li>
                    <li><i class="fas fa-shopping-bag"></i> Pantau semua pesanan</li>
                    <li><i class="fas fa-bar-chart"></i> Lihat statistik penjualan</li>
                    <li><i class="fas fa-envelope"></i> Respon pesan pelanggan</li>
                </ul>
            </div>
        </div>
        
        <!-- Right Side -->
        <div class="auth-right">
            <div class="auth-form">
                <h2>Admin Login</h2>
                <p>Masuk ke panel administrasi</p>
                
                <?php if ($error): ?>
                    <div class="alert alert-danger alert-dismissible fade show" role="alert">
                        <i class="fas fa-exclamation-circle"></i> <?php echo $error; ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>
                
                <form method="POST">
                    <div class="auth-form-group">
                        <label for="name" class="form-label">Username</label>
                        <input type="text" id="name" name="name" class="form-control" 
                               placeholder="Masukkan username" value="admin" required>
                    </div>
                    
                    <div class="auth-form-group">
                        <label for="password" class="form-label">Password</label>
                        <input type="password" id="password" name="password" class="form-control" 
                               placeholder="Masukkan password" required>
                    </div>
                    
                    <button type="submit" class="btn btn-warning w-100">
                        <i class="fas fa-sign-in-alt"></i> Login
                    </button>
                </form>
                
                <div class="alert alert-info mt-4" style="font-size: 12px;">
                    <strong>Demo Credentials:</strong><br>
                    Username: admin<br>
                    Password: admin
                </div>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
