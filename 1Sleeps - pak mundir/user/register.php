<?php
include '../includes/config.php';

if (isUserLoggedIn()) {
    redirect(BASE_URL . 'user/');
}

$error = '';
$success = '';

if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $action = isset($_POST['action']) ? $_POST['action'] : '';

    if ($action == 'register') {

        // DATA YANG BOLEH DISANITIZE
        $name  = sanitize($_POST['name']);
        $email = sanitize($_POST['email']);

        // ❗ PASSWORD JANGAN DISANITIZE
        $password = $_POST['password'];
        $confirm_password = $_POST['confirm_password'];

        // VALIDASI
        if (empty($name) || empty($email) || empty($password) || empty($confirm_password)) {
            $error = 'Semua field harus diisi!';
        } else if (strlen($name) < 3) {
            $error = 'Nama minimal 3 karakter!';
        } else if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            $error = 'Format email tidak valid!';
        } else if (strlen($password) < 6) {
            $error = 'Password minimal 6 karakter!';
        } else if ($password !== $confirm_password) {
            $error = 'Password tidak cocok!';
        } else {

            // CEK EMAIL
            $check_query = "SELECT id FROM users WHERE email = '$email' LIMIT 1";
            $check_result = $conn->query($check_query);

            if ($check_result->num_rows > 0) {
                $error = 'Email sudah terdaftar!';
            } else {

                // ✅ HASH PASSWORD YANG BENAR
                $hashed_password = password_hash($password, PASSWORD_DEFAULT);

                $insert_query = "
                    INSERT INTO users (name, email, password)
                    VALUES ('$name', '$email', '$hashed_password')
                ";

                if ($conn->query($insert_query)) {
                    $success = 'Registrasi berhasil! Silahkan login.';
                    header('refresh:2; url=' . BASE_URL . 'user/login.php');
                } else {
                    $error = 'Terjadi kesalahan saat registrasi!';
                }
            }
        }
    }
}

$page_title = 'Register - Sleeps';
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
                <h1><i class="fas fa-shopping-bag"></i> Sleeps</h1>
                <p>Bergabunglah dengan ribuan pelanggan kami</p>
                <ul>
                    <li><i class="fas fa-check-circle"></i> Akses ke ribuan produk</li>
                    <li><i class="fas fa-heart"></i> Simpan produk favorit</li>
                    <li><i class="fas fa-list"></i> Kelola pesanan dengan mudah</li>
                    <li><i class="fas fa-gift"></i> Dapatkan penawaran spesial</li>
                </ul>
            </div>
        </div>
        
        <!-- Right Side -->
        <div class="auth-right">
            <div class="auth-form">
                <h2>Daftar Akun</h2>
                <p>Buat akun baru untuk berbelanja</p>
                
                <?php if ($error): ?>
                    <div class="alert alert-danger alert-dismissible fade show" role="alert">
                        <i class="fas fa-exclamation-circle"></i> <?php echo $error; ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>
                
                <?php if ($success): ?>
                    <div class="alert alert-success alert-dismissible fade show" role="alert">
                        <i class="fas fa-check-circle"></i> <?php echo $success; ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>
                
                <form method="POST">
                    <input type="hidden" name="action" value="register">
                    
                    <div class="auth-form-group">
                        <label for="name" class="form-label">Nama Lengkap</label>
                        <input type="text" id="name" name="name" class="form-control" 
                               placeholder="Masukkan nama lengkap" required>
                    </div>
                    
                    <div class="auth-form-group">
                        <label for="email" class="form-label">Email</label>
                        <input type="email" id="email" name="email" class="form-control" 
                               placeholder="Masukkan email Anda" required>
                    </div>
                    
                    <div class="auth-form-group">
                        <label for="password" class="form-label">Password</label>
                        <input type="password" id="password" name="password" class="form-control" 
                               placeholder="Minimal 6 karakter" required>
                    </div>
                    
                    <div class="auth-form-group">
                        <label for="confirm_password" class="form-label">Konfirmasi Password</label>
                        <input type="password" id="confirm_password" name="confirm_password" class="form-control" 
                               placeholder="Ulangi password" required>
                    </div>
                    
                    <button type="submit" class="btn btn-warning w-100">
                        <i class="fas fa-user-plus"></i> Daftar
                    </button>
                </form>
                
                <div class="auth-link">
                    <p>Sudah punya akun? <a href="<?php echo BASE_URL; ?>user/login.php">Login di sini</a></p>
                </div>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
