<?php
include '../includes/config.php';

if (!isUserLoggedIn()) {
    redirect(BASE_URL . 'user/login.php');
}

$page_title = 'Profil & Pesanan Saya - Sleeps';
$user_id = $_SESSION['user_id'];

// Get user data
$user_query = "SELECT * FROM users WHERE id = $user_id LIMIT 1";
$user_result = $conn->query($user_query);
$user = $user_result->fetch_assoc();

// Get user orders
$orders_query = "SELECT * FROM orders WHERE user_id = $user_id ORDER BY placed_on DESC";
$orders_result = $conn->query($orders_query);
?>

<?php include '../includes/header.php'; ?>

<section style="min-height: 500px;">
    <div class="container-fluid px-lg-5 py-5">
        <div class="profile-container">
            <!-- Sidebar -->
            <aside class="profile-sidebar">
                <div class="text-center mb-4">
                    <div class="profile-avatar">
                        <i class="fas fa-user"></i>
                    </div>
                    <h5><?php echo $user['name']; ?></h5>
                    <p class="text-muted profile-email"><?php echo $user['email']; ?></p>
                </div>
                
                <ul class="profile-menu">
                    <li><a href="#profile" class="active" onclick="showSection('profile')"><i class="fas fa-user"></i> Data Profil</a></li>
                    <li><a href="#orders" onclick="showSection('orders')"><i class="fas fa-shopping-bag"></i> Riwayat Pesanan</a></li>
                    <li><a href="<?php echo BASE_URL; ?>user/logout.php"><i class="fas fa-sign-out-alt"></i> Logout</a></li>
                </ul>
            </aside>
            
            <!-- Main Content -->
            <main class="profile-content">
                <!-- Profile Section -->
                <div id="profile" class="content-section">
                    <h4 class="mb-4"><i class="fas fa-user"></i> Data Profil Saya</h4>
                    
                    <div class="row">
                        <div class="col-md-6">
                            <div class="mb-4">
                                <label class="form-label fw-bold">Nama Lengkap</label>
                                <p><?php echo $user['name']; ?></p>
                            </div>
                            
                            <div class="mb-4">
                                <label class="form-label fw-bold">Email</label>
                                <p><?php echo $user['email']; ?></p>
                            </div>
                            
                            <div class="mb-4">
                                <label class="form-label fw-bold">Tanggal Daftar</label>
                                <p><?php echo date('d F Y', strtotime($user['created_at'])); ?></p>
                            </div>
                        </div>
                    </div>
                </div>
                
                <!-- Orders Section -->
                <div id="orders" class="content-section" style="display: none;">
                    <h4 class="mb-4"><i class="fas fa-shopping-bag"></i> Riwayat Pesanan</h4>
                    
                    <?php if ($orders_result->num_rows > 0): ?>
                        <?php while ($order = $orders_result->fetch_assoc()): ?>
                            <div class="order-item">
                                <div class="order-header">
                                    <div>
                                        <div class="order-id">Pesanan #<?php echo $order['id']; ?></div>
                                        <div class="order-date">
                                            <i class="fas fa-calendar"></i> 
                                            <?php echo date('d F Y', strtotime($order['placed_on'])); ?>
                                        </div>
                                    </div>
                                    <div>
                                        <span class="order-status <?php echo strtolower($order['payment_status']); ?>">
                                            <i class="fas fa-<?php echo $order['payment_status'] == 'paid' ? 'check-circle' : 'clock'; ?>"></i>
                                            <?php echo ucfirst($order['payment_status']); ?>
                                        </span>
                                    </div>
                                </div>
                                
                                <div class="order-products">
                                    <h6 class="mb-3">Produk Dipesan:</h6>
                                    <?php 
                                    $products = explode(' | ', trim($order['total_products'], ' | '));
                                    foreach ($products as $product):
                                    ?>
                                        <div class="order-product-item">
                                            <span><?php echo trim($product); ?></span>
                                        </div>
                                    <?php endforeach; ?>
                                </div>
                                
                                <div class="mt-3">
                                    <p class="mb-2"><strong>Pengiriman ke:</strong> <?php echo $order['address']; ?></p>
                                    <p class="mb-2"><strong>Metode Pembayaran:</strong> <?php echo str_replace('_', ' ', ucfirst($order['method'])); ?></p>
                                </div>
                                
                                <div class="order-total">
                                    Total: Rp <?php echo number_format($order['total_price'], 0, ',', '.'); ?>
                                </div>
                            </div>
                        <?php endwhile; ?>
                    <?php else: ?>
                        <div class="alert alert-info">
                            <i class="fas fa-info-circle"></i> Anda belum memiliki pesanan. <a href="<?php echo BASE_URL; ?>user/">Mulai belanja sekarang</a>
                        </div>
                    <?php endif; ?>
                </div>
            </main>
        </div>
    </div>
</section>

<?php include '../includes/footer.php'; ?>

<script>
function showSection(section) {
    // Hide all sections
    document.querySelectorAll('.content-section').forEach(el => el.style.display = 'none');
    
    // Show selected section
    document.getElementById(section).style.display = 'block';
    
    // Update menu active state
    document.querySelectorAll('.profile-menu a').forEach(el => el.classList.remove('active'));
    event.target.classList.add('active');
}
</script>
