<?php
include '../includes/config.php';

if (!isUserLoggedIn()) {
    redirect(BASE_URL . 'user/login.php');
}

$page_title = 'Bukti Pembayaran - Sleeps';
$user_id = (int) $_SESSION['user_id'];
$order_id = isset($_GET['id']) ? (int) $_GET['id'] : 0;

if ($order_id <= 0) {
    redirect(BASE_URL . 'user/orders.php');
}

$order_query = "SELECT * FROM orders WHERE id = $order_id AND user_id = $user_id LIMIT 1";
$order_result = $conn->query($order_query);
$order = $order_result ? $order_result->fetch_assoc() : null;

if (!$order) {
    redirect(BASE_URL . 'user/orders.php');
}

$products = explode(' | ', trim($order['total_products'], ' | '));
?>
<!doctype html>
<html lang="id">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><?php echo $page_title; ?></title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css">
    <style>
        body { background: #f6f7f9; }
        .receipt { max-width: 820px; margin: 32px auto; background: #fff; border: 1px solid #eee; }
        .receipt-header { padding: 24px 28px; border-bottom: 1px solid #eee; }
        .receipt-body { padding: 24px 28px; }
        .receipt-footer { padding: 16px 28px; border-top: 1px solid #eee; }
        .receipt-title { font-size: 22px; font-weight: 700; margin: 0; }
        .muted { color: #666; }
        .badge-status { font-size: 12px; padding: 6px 10px; }
        .product-list { margin: 0; padding-left: 18px; }
        .product-list li { margin-bottom: 6px; }
        .actions { display: flex; gap: 8px; }
        @media print {
            body { background: #fff; }
            .no-print { display: none !important; }
            .receipt { border: none; margin: 0; }
        }
    </style>
</head>
<body>
    <div class="receipt shadow-sm">
        <div class="receipt-header d-flex justify-content-between align-items-start">
            <div>
                <div class="receipt-title">Bukti Pembayaran</div>
                <div class="muted">Sleeps</div>
            </div>
            <div class="text-end">
                <div class="muted">No. Pesanan</div>
                <div><strong>#<?php echo $order['id']; ?></strong></div>
                <span class="badge bg-<?php echo $order['payment_status'] == 'paid' ? 'success' : 'warning'; ?> badge-status">
                    <?php echo ucfirst($order['payment_status']); ?>
                </span>
            </div>
        </div>

        <div class="receipt-body">
            <div class="row mb-3">
                <div class="col-md-6 mb-3 mb-md-0">
                    <div class="muted">Nama</div>
                    <div><strong><?php echo $order['name']; ?></strong></div>
                    <div class="muted mt-2">Email</div>
                    <div><?php echo $order['email']; ?></div>
                    <div class="muted mt-2">No HP</div>
                    <div><?php echo $order['number']; ?></div>
                </div>
                <div class="col-md-6">
                    <div class="muted">Tanggal Pesanan</div>
                    <div><?php echo date('d F Y', strtotime($order['placed_on'])); ?></div>
                    <div class="muted mt-2">Metode Pembayaran</div>
                    <div><?php echo str_replace('_', ' ', ucfirst($order['method'])); ?></div>
                    <div class="muted mt-2">Alamat Pengiriman</div>
                    <div><?php echo $order['address']; ?></div>
                </div>
            </div>

            <h6 class="mb-2">Rincian Produk</h6>
            <ul class="product-list">
                <?php foreach ($products as $product): ?>
                    <li><?php echo trim($product); ?></li>
                <?php endforeach; ?>
            </ul>

            <div class="mt-3 d-flex justify-content-between">
                <div class="muted">Total Pembayaran</div>
                <div><strong>Rp <?php echo number_format($order['total_price'], 0, ',', '.'); ?></strong></div>
            </div>
        </div>

        <div class="receipt-footer d-flex justify-content-between align-items-center">
            <div class="muted">Terima kasih telah berbelanja di Sleeps.</div>
            <div class="actions no-print">
                <a class="btn btn-outline-secondary" href="<?php echo BASE_URL; ?>user/orders.php">Kembali</a>
                <button class="btn btn-warning" onclick="window.print()">
                    Cetak PDF
                </button>
            </div>
        </div>
    </div>
</body>
</html>
