<?php
include '../includes/config.php';

if (!isAdminLoggedIn()) {
    redirect(BASE_URL . 'admin/login.php');
}

$page_title = 'Dashboard Admin - Sleeps';

// ============================
// STATISTIK
// ============================
$total_products = $conn->query("SELECT COUNT(*) AS count FROM products")
                        ->fetch_assoc()['count'];

$total_users = $conn->query("SELECT COUNT(*) AS count FROM users")
                     ->fetch_assoc()['count'];

$total_orders = $conn->query("SELECT COUNT(*) AS count FROM orders")
                      ->fetch_assoc()['count'];

$pending_payments = $conn->query("
    SELECT COUNT(*) AS count 
    FROM orders 
    WHERE payment_status = 'pending'
")->fetch_assoc()['count'];

$total_revenue = $conn->query("
    SELECT SUM(total_price) AS total 
    FROM orders 
    WHERE payment_status = 'paid'
")->fetch_assoc()['total'] ?? 0;

// ============================
// DATA TERBARU
// ============================
$recent_orders = $conn->query("
    SELECT * FROM orders 
    ORDER BY placed_on DESC 
    LIMIT 5
");

$unread_messages = $conn->query("
    SELECT COUNT(*) AS count 
    FROM messages
")->fetch_assoc()['count'];
?>

<?php include __DIR__ . '/admin_header.php'; ?>

<!-- MAIN CONTENT -->
<div class="container-fluid px-4 py-5">
    <h1 class="mb-5">
        <i class="fas fa-chart-line"></i> Dashboard
    </h1>

    <!-- STAT CARDS -->
    <div class="row mb-5">
        <div class="col-md-6 col-lg-3 mb-4">
            <div class="stat-card">
                <i class="fas fa-box"></i>
                <h3><?= $total_products ?></h3>
                <p>Total Produk</p>
            </div>
        </div>

        <div class="col-md-6 col-lg-3 mb-4">
            <div class="stat-card">
                <i class="fas fa-users"></i>
                <h3><?= $total_users ?></h3>
                <p>Total User</p>
            </div>
        </div>

        <div class="col-md-6 col-lg-3 mb-4">
            <div class="stat-card">
                <i class="fas fa-shopping-bag"></i>
                <h3><?= $total_orders ?></h3>
                <p>Total Pesanan</p>
            </div>
        </div>

        <div class="col-md-6 col-lg-3 mb-4">
            <div class="stat-card">
                <i class="fas fa-clock"></i>
                <h3><?= $pending_payments ?></h3>
                <p>Pembayaran Pending</p>
            </div>
        </div>
    </div>

    <!-- REVENUE -->
    <div class="row mb-5">
        <div class="col-lg-8">
            <div class="stat-card">
                <i class="fas fa-rupiah-sign"></i>
                <h3>Rp <?= number_format($total_revenue, 0, ',', '.') ?></h3>
                <p>Total Pendapatan (Paid Orders)</p>
            </div>
        </div>

        <div class="col-lg-4">
            <div class="stat-card">
                <i class="fas fa-envelope"></i>
                <h3><?= $unread_messages ?></h3>
                <p>Pesan Masuk</p>
            </div>
        </div>
    </div>

    <!-- PESANAN TERBARU -->
    <div class="card">
        <div class="card-header bg-warning text-white">
            <h5 class="mb-0">
                <i class="fas fa-list"></i> Pesanan Terbaru
            </h5>
        </div>

        <div class="card-body table-responsive">
            <table class="table table-hover">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Nama</th>
                        <th>Total</th>
                        <th>Status</th>
                        <th>Tanggal</th>
                        <th>Aksi</th>
                    </tr>
                </thead>
                <tbody>
                    <?php while ($order = $recent_orders->fetch_assoc()): ?>
                        <tr>
                            <td>#<?= $order['id'] ?></td>
                            <td><?= htmlspecialchars($order['name']) ?></td>
                            <td>Rp <?= number_format($order['total_price'], 0, ',', '.') ?></td>
                            <td>
                                <span class="badge bg-<?= $order['payment_status'] == 'paid' ? 'success' : 'warning' ?>">
                                    <?= ucfirst($order['payment_status']) ?>
                                </span>
                            </td>
                            <td><?= date('d/m/Y', strtotime($order['placed_on'])) ?></td>
                            <td>
                                <a href="<?= BASE_URL ?>admin/manage_orders.php?id=<?= $order['id'] ?>"
                                   class="btn btn-sm btn-info">
                                    <i class="fas fa-eye"></i> Detail
                                </a>
                            </td>
                        </tr>
                    <?php endwhile; ?>
                </tbody>
            </table>
        </div>
    </div>
</div>

<?php include __DIR__ . '/admin_footer.php'; ?>
