<?php
include '../includes/config.php';

if (!isUserLoggedIn()) {
    redirect(BASE_URL . 'user/login.php');
}

$page_title = 'Checkout - Sleeps';
$user_id = $_SESSION['user_id'];
$error = '';
$success = '';

// Get user data
$user_query = "SELECT * FROM users WHERE id = $user_id LIMIT 1";
$user_result = $conn->query($user_query);
$user = $user_result->fetch_assoc();

// Get cart items
$cart_query = "SELECT * FROM cart WHERE user_id = $user_id";
$cart_result = $conn->query($cart_query);

if ($cart_result->num_rows == 0) {
    redirect(BASE_URL . 'user/cart.php');
}

$cart_items = [];
$total_price = 0;
$total_products = '';

while ($item = $cart_result->fetch_assoc()) {
    $item['subtotal'] = $item['price'] * $item['quantity'];
    $total_price += $item['subtotal'];
    $total_products .= $item['name'] . ' (' . $item['quantity'] . ') - Rp ' . number_format($item['subtotal'], 0, ',', '.') . ' | ';
    $cart_items[] = $item;
}

// Handle checkout
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $name = sanitize($_POST['name']);
    $number = sanitize($_POST['number']);
    $email = sanitize($_POST['email']);
    $address = sanitize($_POST['address']);
    $method = sanitize($_POST['method']);
    
    // Validasi
    if (empty($name) || empty($number) || empty($email) || empty($address) || empty($method)) {
        $error = 'Semua field harus diisi!';
    } elseif (!preg_match('/^[0-9]{10,12}$/', $number)) {
        $error = 'Nomor HP harus 10-12 digit!';
    } else {
        // Insert order
        $total_products_clean = rtrim($total_products, ' | ');
        $placed_on = date('Y-m-d');
        
        $insert_query = "INSERT INTO orders (user_id, name, number, email, method, address, total_products, total_price, placed_on, payment_status) 
                         VALUES ($user_id, '$name', '$number', '$email', '$method', '$address', '$total_products_clean', $total_price, '$placed_on', 'pending')";
        
        if ($conn->query($insert_query)) {
            // Clear cart
            $conn->query("DELETE FROM cart WHERE user_id = $user_id");
            
            $success = 'Pesanan berhasil dibuat! Silahkan tunggu konfirmasi pembayaran.';
            header('refresh:2; url=' . BASE_URL . 'user/orders.php');
        } else {
            $error = 'Terjadi kesalahan saat memproses pesanan!';
        }
    }
}
?>

<?php include '../includes/header.php'; ?>

<section style="min-height: 500px;">
    <div class="container-fluid px-lg-5 py-5">
        <h2 class="mb-4"><i class="fas fa-credit-card"></i> Checkout</h2>
        
        <div class="row">
            <!-- Order Summary -->
            <div class="col-lg-8">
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
                
                <div class="card mb-4">
                    <div class="card-header bg-warning text-white">
                        <h5 class="mb-0"><i class="fas fa-shopping-bag"></i> Ringkasan Pesanan</h5>
                    </div>
                    <div class="card-body">
                        <?php foreach ($cart_items as $item): ?>
                            <div class="d-flex justify-content-between align-items-center mb-3 pb-3 border-bottom">
                                <div>
                                    <h6 class="mb-1"><?php echo $item['name']; ?></h6>
                                    <small class="text-muted">Jumlah: <?php echo $item['quantity']; ?></small>
                                </div>
                                <div class="text-end">
                                    <p class="mb-0 text-warning fw-bold">Rp <?php echo number_format($item['price'], 0, ',', '.'); ?></p>
                                    <small>Subtotal: Rp <?php echo number_format($item['subtotal'], 0, ',', '.'); ?></small>
                                </div>
                            </div>
                        <?php endforeach; ?>
                        
                        <div class="d-flex justify-content-between align-items-center mt-4">
                            <h5>Total Pembayaran:</h5>
                            <h4 class="text-warning fw-bold">Rp <?php echo number_format($total_price, 0, ',', '.'); ?></h4>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- Checkout Form -->
            <div class="col-lg-4">
                <div class="card">
                    <div class="card-header bg-warning text-white">
                        <h5 class="mb-0"><i class="fas fa-address-book"></i> Data Pengiriman</h5>
                    </div>
                    <div class="card-body">
                        <form method="POST">
                            <div class="mb-3">
                                <label for="name" class="form-label">Nama Penerima</label>
                                <input type="text" class="form-control" id="name" name="name" 
                                       value="<?php echo isset($_POST['name']) ? htmlspecialchars($_POST['name']) : $user['name']; ?>" required>
                            </div>
                            
                            <div class="mb-3">
                                <label for="number" class="form-label">Nomor HP</label>
                                <input type="tel" class="form-control" id="number" name="number" 
                                       placeholder="08xxxx" value="<?php echo isset($_POST['number']) ? htmlspecialchars($_POST['number']) : ''; ?>" required>
                            </div>
                            
                            <div class="mb-3">
                                <label for="email" class="form-label">Email</label>
                                <input type="email" class="form-control" id="email" name="email" 
                                       value="<?php echo isset($_POST['email']) ? htmlspecialchars($_POST['email']) : $user['email']; ?>" required>
                            </div>
                            
                            <div class="mb-3">
                                <label for="address" class="form-label">Alamat Lengkap</label>
                                <textarea class="form-control" id="address" name="address" rows="3" required><?php echo isset($_POST['address']) ? htmlspecialchars($_POST['address']) : ''; ?></textarea>
                            </div>
                            
                            <div class="mb-3">
                                <label for="method" class="form-label">Metode Pembayaran</label>
                                <select class="form-select" id="method" name="method" required>
                                    <option value="">-- Pilih Metode --</option>
                                    <option value="transfer_bank">Transfer Bank</option>
                                    <option value="e_wallet">E-Wallet (GCash/Dana)</option>
                                    <option value="cash_on_delivery">Bayar di Tempat (COD)</option>
                                </select>
                            </div>
                            
                            <button type="submit" class="btn btn-warning w-100 py-2 fw-bold">
                                <i class="fas fa-check-circle"></i> Konfirmasi Pesanan
                            </button>
                            
                            <a href="<?php echo BASE_URL; ?>user/cart.php" class="btn btn-outline-warning w-100 py-2 mt-2">
                                <i class="fas fa-arrow-left"></i> Kembali ke Keranjang
                            </a>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<?php include '../includes/footer.php'; ?>
