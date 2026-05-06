<?php
include '../includes/config.php';

if (isUserLoggedIn()) {
    redirect(BASE_URL . 'user/');
}

$error = '';
$success = '';

if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $action = isset($_POST['action']) ? $_POST['action'] : '';
    
    if ($action == 'login') {
        $email = sanitize($_POST['email']);
        $password = $_POST['password'];
        
        if (empty($email) || empty($password)) {
            $error = 'Email dan password harus diisi!';
        } else {
            $query = "SELECT * FROM users WHERE email = '$email' LIMIT 1";
            $result = $conn->query($query);
            
            if ($result->num_rows > 0) {
                $user = $result->fetch_assoc();
                if (password_verify($password, $user['password'])) {
                    $_SESSION['user_id'] = $user['id'];
                    $_SESSION['user_name'] = $user['name'];
                    redirect(BASE_URL . 'user/');
                } else {
                    $error = 'Sandi salah!';
                }

            } else {
                $error = 'Email tidak terdaftar!';
            }
        }
    }
}

$page_title = 'Login - Sleeps';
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
                <p>Belanja Alat Tidur berkualitas dengan harga terjangkau</p>
                <ul>
                    <li><i class="fas fa-check-circle"></i> Produk pilihan terbaik</li>
                    <li><i class="fas fa-truck"></i> Pengiriman cepat ke seluruh kota</li>
                    <li><i class="fas fa-shield-alt"></i> Transaksi aman dan terpercaya</li>
                    <li><i class="fas fa-headset"></i> Layanan pelanggan 24/7</li>
                </ul>
            </div>
        </div>
        
        <!-- Right Side -->
        <div class="auth-right">
            <div class="auth-form">
                <h2>Login</h2>
                <p>Masuk ke akun Anda untuk melanjutkan</p>
                
                <?php if ($error): ?>
                    <div class="alert alert-danger alert-dismissible fade show" role="alert">
                        <i class="fas fa-exclamation-circle"></i> <?php echo $error; ?>
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <?php endif; ?>
                
                <form method="POST">
                    <input type="hidden" name="action" value="login">
                    
                    <div class="auth-form-group">
                        <label for="email" class="form-label">Email</label>
                        <input type="email" id="email" name="email" class="form-control" 
                               placeholder="Masukkan email Anda" required>
                    </div>
                    
                    <div class="auth-form-group">
                        <label for="password" class="form-label">Password</label>
                        <input type="password" id="password" name="password" class="form-control" 
                               placeholder="Masukkan password Anda" required>
                    </div>
                    
                    <button type="submit" class="btn btn-warning w-100">
                        <i class="fas fa-sign-in-alt"></i> Login
                    </button>
                </form>
                
                <div class="auth-link">
                    <p>Belum punya akun? <a href="<?php echo BASE_URL; ?>user/register.php">Daftar di sini</a></p>
                </div>
            </div>
        </div>
    </div>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
