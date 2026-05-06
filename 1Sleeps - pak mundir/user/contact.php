<?php
include '../includes/config.php';

if (!isUserLoggedIn()) {
    redirect(BASE_URL . 'user/login.php');
}

$page_title = 'Hubungi Kami - Sleeps';
$user_id = $_SESSION['user_id'];
$error = '';
$success = '';

// Get user data
$user_query = "SELECT * FROM users WHERE id = $user_id LIMIT 1";
$user_result = $conn->query($user_query);
$user = $user_result->fetch_assoc();

// Handle contact form
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $name = sanitize($_POST['name']);
    $email = sanitize($_POST['email']);
    $number = sanitize($_POST['number']);
    $message = sanitize($_POST['message']);
    
    // Validasi
    if (empty($name) || empty($email) || empty($number) || empty($message)) {
        $error = 'Semua field harus diisi!';
    } elseif (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        $error = 'Format email tidak valid!';
    } else {
        // Insert message
        $insert_query = "INSERT INTO messages (user_id, name, email, number, message) 
                         VALUES ($user_id, '$name', '$email', '$number', '$message')";
        
        if ($conn->query($insert_query)) {
            $success = 'Pesan Anda berhasil dikirim! Tim kami akan segera merespons.';
            // Reset form
            $name = '';
            $email = '';
            $number = '';
            $message = '';
        } else {
            $error = 'Terjadi kesalahan saat mengirim pesan!';
        }
    }
}
?>

<?php include '../includes/header.php'; ?>

<section style="min-height: 500px;">
    <div class="container-fluid px-lg-5 py-5">
        <h2 class="mb-4"><i class="fas fa-envelope"></i> Hubungi Kami</h2>
        
        <div class="row">
            <!-- Contact Info -->
            <div class="col-lg-4 mb-4">
                <div class="card">
                    <div class="card-body">
                        <h5 class="card-title mb-4">Informasi Kontak</h5>
                        
                        <div class="mb-4">
                            <h6 class="text-warning"><i class="fas fa-phone"></i> Telepon</h6>
                            <p class="mb-0">+62 882 3554 7739</p>
                        </div>
                        
                        <div class="mb-4">
                            <h6 class="text-warning"><i class="fas fa-envelope"></i> Email</h6>
                            <p class="mb-0">info@barokah99.com</p>
                        </div>
                        
                        <div class="mb-4">
                            <h6 class="text-warning"><i class="fas fa-map-marker-alt"></i> Alamat</h6>
                            <p class="mb-0">Jl. Piranha No. 123, Kota Naurusap</p>
                        </div>
                        
                        <div>
                            <h6 class="text-warning"><i class="fas fa-clock"></i> Jam Operasional</h6>
                            <p class="mb-0">Senin - Jumat: 08:00 - 17:00</p>
                            <p class="mb-0">Sabtu: 08:00 - 16:00</p>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- Contact Form -->
            <div class="col-lg-8">
                <div class="card">
                    <div class="card-header bg-warning text-white">
                        <h5 class="mb-0"><i class="fas fa-paper-plane"></i> Kirim Pesan</h5>
                    </div>
                    <div class="card-body">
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
                            <div class="row">
                                <div class="col-md-6 mb-3">
                                    <label for="name" class="form-label">Nama Lengkap</label>
                                    <input type="text" class="form-control" id="name" name="name" 
                                           value="<?php echo $name ?? $user['name']; ?>" required>
                                </div>
                                
                                <div class="col-md-6 mb-3">
                                    <label for="email" class="form-label">Email</label>
                                    <input type="email" class="form-control" id="email" name="email" 
                                           value="<?php echo $email ?? $user['email']; ?>" required>
                                </div>
                            </div>
                            
                            <div class="mb-3">
                                <label for="number" class="form-label">Nomor Telepon</label>
                                <input type="tel" class="form-control" id="number" name="number" 
                                       placeholder="08xxxx" value="<?php echo $number ?? ''; ?>" required>
                            </div>
                            
                            <div class="mb-3">
                                <label for="message" class="form-label">Pesan</label>
                                <textarea class="form-control" id="message" name="message" rows="6" 
                                          placeholder="Tulis pesan Anda..." required><?php echo $message ?? ''; ?></textarea>
                            </div>
                            
                            <button type="submit" class="btn btn-warning">
                                <i class="fas fa-paper-plane"></i> Kirim Pesan
                            </button>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<?php include '../includes/footer.php'; ?>
