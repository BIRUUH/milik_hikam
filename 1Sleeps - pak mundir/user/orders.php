<?php
include '../includes/config.php';

if (!isUserLoggedIn()) {
    redirect(BASE_URL . 'user/login.php');
}

$page_title = 'Riwayat Pesanan - Sleeps';
$user_id = $_SESSION['user_id'];

// Get user orders
$orders_query = "SELECT * FROM orders WHERE user_id = $user_id ORDER BY placed_on DESC";
$orders_result = $conn->query($orders_query);
?>

<?php include '../includes/header.php'; ?>

<section style="min-height: 500px;">
    <div class="container-fluid px-lg-5 py-5">
        <h2 class="mb-4"><i class="fas fa-shopping-bag"></i> Riwayat Pesanan</h2>
        
        <?php if ($orders_result->num_rows > 0): ?>
            <div class="row">
                <div class="col-lg-8">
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
                            <div class="mt-3">
                                <?php if ($order['payment_status'] == 'paid'): ?>
                                    <a class="btn btn-sm btn-warning"
                                       href="<?php echo BASE_URL; ?>user/receipt.php?id=<?php echo $order['id']; ?>"
                                       target="_blank" rel="noopener">
                                        <i class="fas fa-file-pdf"></i> Cetak Bukti Pembayaran
                                    </a>
                                <?php else: ?>
                                    <button class="btn btn-sm btn-outline-secondary" type="button" disabled>
                                        <i class="fas fa-file-pdf"></i> Bukti Pembayaran (Menunggu)
                                    </button>
                                <?php endif; ?>
                            </div>
                        </div>
                    <?php endwhile; ?>
                </div>
            </div>
        <?php else: ?>
            <div class="alert alert-info">
                <i class="fas fa-info-circle"></i> Anda belum memiliki pesanan. <a href="<?php echo BASE_URL; ?>user/">Mulai belanja sekarang</a>
            </div>
        <?php endif; ?>
    </div>
</section>

<?php include '../includes/footer.php'; ?>
