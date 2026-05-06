<?php
include '../includes/config.php';

if (!isAdminLoggedIn()) {
    redirect(BASE_URL . 'admin/login.php');
}

$page_title = 'Manajemen Pesanan - Admin Sleeps';

$success = '';
$error = '';

// Handle update payment status
if ($_SERVER['REQUEST_METHOD'] == 'POST' && isset($_POST['action']) && $_POST['action'] == 'update_status') {
    $order_id = (int)$_POST['order_id'];
    $payment_status = sanitize($_POST['payment_status']);
    
    if ($conn->query("UPDATE orders SET payment_status = '$payment_status' WHERE id = $order_id")) {
        $success = 'Status pembayaran berhasil diperbarui!';
    }
}
// Handle delete order
if ($_SERVER['REQUEST_METHOD'] == 'POST' && isset($_POST['action']) && $_POST['action'] == 'delete_order') {
    $order_id = (int)$_POST['order_id'];
    if ($conn->query("DELETE FROM orders WHERE id = $order_id")) {
        $success = 'Pesanan berhasil dihapus!';
    } else {
        $error = 'Gagal menghapus pesanan.';
    }
}

// Get all orders
$orders_result = $conn->query("SELECT * FROM orders ORDER BY placed_on DESC");
?>

<?php include './admin_header.php'; ?>

<!-- Main Content -->
<div class="container-fluid px-4 py-5">
    <h1 class="mb-5"><i class="fas fa-shopping-bag"></i> Manajemen Pesanan</h1>
    
    <?php if ($success): ?>
        <div class="alert alert-success alert-dismissible fade show" role="alert">
            <i class="fas fa-check-circle"></i> <?php echo $success; ?>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    <?php endif; ?>
    <?php if ($error): ?>
        <div class="alert alert-danger alert-dismissible fade show" role="alert">
            <i class="fas fa-exclamation-triangle"></i> <?php echo $error; ?>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    <?php endif; ?>
    
    <!-- Orders Table -->
    <div class="card">
        <div class="card-header bg-warning text-white">
            <h5 class="mb-0"><i class="fas fa-list"></i> Daftar Pesanan</h5>
        </div>
        <div class="card-body">
            <div class="table-responsive">
                <table class="table table-hover">
                    <thead>
                        <tr>
                            <th>ID Pesanan</th>
                            <th>Nama Pembeli</th>
                            <th>Total Harga</th>
                            <th>Metode</th>
                            <th>Status</th>
                            <th>Tanggal</th>
                            <th>Aksi</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php while ($order = $orders_result->fetch_assoc()): ?>
                            <tr>
                                <td><strong>#<?php echo $order['id']; ?></strong></td>
                                <td><?php echo $order['name']; ?></td>
                                <td>Rp <?php echo number_format($order['total_price'], 0, ',', '.'); ?></td>
                                <td><?php echo str_replace('_', ' ', ucfirst($order['method'])); ?></td>
                                <td>
                                    <form method="POST" style="display: inline;">
                                        <input type="hidden" name="action" value="update_status">
                                        <input type="hidden" name="order_id" value="<?php echo $order['id']; ?>">
                                        <select name="payment_status" class="form-select form-select-sm" 
                                                onchange="this.form.submit()">
                                            <option value="pending" <?php echo $order['payment_status'] == 'pending' ? 'selected' : ''; ?>>Pending</option>
                                            <option value="paid" <?php echo $order['payment_status'] == 'paid' ? 'selected' : ''; ?>>Paid</option>
                                        </select>
                                    </form>
                                </td>
                                <td><?php echo date('d/m/Y', strtotime($order['placed_on'])); ?></td>
                                <td>
                                    <button class="btn btn-sm btn-info" data-bs-toggle="modal" 
                                            data-bs-target="#detailModal<?php echo $order['id']; ?>">
                                        <i class="fas fa-eye"></i> Detail
                                    </button>
                                    <form method="POST" style="display: inline;" 
                                          onsubmit="return confirm('Hapus pesanan ini? Tindakan ini tidak dapat dibatalkan.');">
                                        <input type="hidden" name="action" value="delete_order">
                                        <input type="hidden" name="order_id" value="<?php echo $order['id']; ?>">
                                        <button type="submit" class="btn btn-sm btn-danger">
                                            <i class="fas fa-trash"></i> Hapus
                                        </button>
                                    </form>
                                </td>
                            </tr>
                            
                            <!-- Detail Modal -->
                            <div class="modal fade" id="detailModal<?php echo $order['id']; ?>" tabindex="-1">
                                <div class="modal-dialog">
                                    <div class="modal-content">
                                        <div class="modal-header bg-warning text-white">
                                            <h5 class="modal-title">Detail Pesanan #<?php echo $order['id']; ?></h5>
                                            <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                                        </div>
                                        <div class="modal-body">
                                            <p><strong>Nama:</strong> <?php echo $order['name']; ?></p>
                                            <p><strong>Email:</strong> <?php echo $order['email']; ?></p>
                                            <p><strong>No HP:</strong> <?php echo $order['number']; ?></p>
                                            <p><strong>Alamat:</strong> <?php echo $order['address']; ?></p>
                                            <p><strong>Metode:</strong> <?php echo str_replace('_', ' ', ucfirst($order['method'])); ?></p>
                                            <hr>
                                            <h6>Produk:</h6>
                                            <?php 
                                            $products = explode(' | ', trim($order['total_products'], ' | '));
                                            foreach ($products as $product):
                                            ?>
                                                <p class="mb-1">• <?php echo trim($product); ?></p>
                                            <?php endforeach; ?>
                                            <hr>
                                            <p><strong>Total:</strong> Rp <?php echo number_format($order['total_price'], 0, ',', '.'); ?></p>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        <?php endwhile; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<?php include './admin_footer.php'; ?>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
