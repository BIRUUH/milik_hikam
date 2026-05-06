<?php
include '../includes/config.php';

if (!isUserLoggedIn()) {
    redirect(BASE_URL . 'user/login.php');
}

$page_title = 'Keranjang Belanja - Sleeps';
$user_id = $_SESSION['user_id'];

// ============================
// HANDLE AKSI CART
// ============================
if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    $action = sanitize($_POST['action']);

    // UPDATE JUMLAH
    if ($action === 'update_quantity') {
        $cart_id = (int)$_POST['cart_id'];
        $operation = isset($_POST['operation']) ? sanitize($_POST['operation']) : 'set';
        $quantity = isset($_POST['quantity']) ? (int)$_POST['quantity'] : 0;

        $current_qty = 0;
        $qty_query = $conn->query("SELECT quantity FROM cart WHERE id = $cart_id AND user_id = $user_id LIMIT 1");
        if ($qty_query && $qty_query->num_rows > 0) {
            $current_qty = (int)$qty_query->fetch_assoc()['quantity'];
        }

        if ($operation === 'increase') {
            $quantity = $current_qty + 1;
        } elseif ($operation === 'decrease') {
            $quantity = $current_qty - 1;
        }

        if ($quantity > 0) {
            $conn->query("
                UPDATE cart 
                SET quantity = $quantity 
                WHERE id = $cart_id AND user_id = $user_id
            ");
        } else {
            $conn->query("
                DELETE FROM cart 
                WHERE id = $cart_id AND user_id = $user_id
            ");
        }

        redirect(BASE_URL . 'user/cart.php');
    }

    // HAPUS ITEM
    if ($action === 'delete_item') {
        $cart_id = (int)$_POST['cart_id'];
        $conn->query("
            DELETE FROM cart 
            WHERE id = $cart_id AND user_id = $user_id
        ");
        redirect(BASE_URL . 'user/cart.php');
    }
}

// ============================
// AMBIL DATA CART (TANPA JOIN)
// ============================
$cart_items = [];
$total_price = 0;

$result = $conn->query("
    SELECT * FROM cart
    WHERE user_id = $user_id
    ORDER BY added_at DESC
");

while ($item = $result->fetch_assoc()) {
    $item['subtotal'] = $item['price'] * $item['quantity'];
    $total_price += $item['subtotal'];
    $cart_items[] = $item;
}
?>

<?php include '../includes/header.php'; ?>

<section style="min-height:500px;">
    <div class="container-fluid px-lg-5 py-5">
        <h2 class="mb-4">
            <i class="fas fa-shopping-cart"></i> Keranjang Belanja
        </h2>

        <?php if (count($cart_items) > 0): ?>
        <div class="cart-container">

            <!-- CART ITEMS -->
            <div class="cart-items">
                <?php foreach ($cart_items as $item): ?>
                <div class="cart-item">

                    <!-- GAMBAR -->
                    <div class="cart-item-image">
                        <img src="<?= BASE_URL ?>uploads/products/<?= $item['image'] ?: 'placeholder.png' ?>"
                             alt="<?= htmlspecialchars($item['name']) ?>"
                             style="width:100px;">
                    </div>

                    <!-- DETAIL -->
                    <div class="cart-item-details">
                        <h6><?= htmlspecialchars($item['name']) ?></h6>
                        <p>Rp <?= number_format($item['price'],0,',','.') ?></p>

                        <!-- QTY -->
                        <form method="POST" class="qty-form">
                            <input type="hidden" name="action" value="update_quantity">
                            <input type="hidden" name="cart_id" value="<?= $item['id'] ?>">

                            <button type="submit" class="btn-qty" name="operation" value="decrease">-</button>

                            <input type="number" class="qty-input" name="quantity"
                                   value="<?= $item['quantity'] ?>"
                                   min="1">

                            <button type="submit" class="btn-qty" name="operation" value="increase">+</button>
                            <button type="submit" class="btn btn-sm btn-outline-warning" name="operation" value="set">Update</button>
                        </form>

                        <p style="margin-top:10px;font-weight:bold;">
                            Subtotal: Rp <?= number_format($item['subtotal'],0,',','.') ?>
                        </p>

                        <!-- DELETE -->
                        <form method="POST">
                            <input type="hidden" name="action" value="delete_item">
                            <input type="hidden" name="cart_id" value="<?= $item['id'] ?>">
                            <button class="btn btn-sm btn-danger">
                                <i class="fas fa-trash"></i> Hapus
                            </button>
                        </form>
                    </div>
                </div>
                <?php endforeach; ?>
            </div>

            <!-- RINGKASAN -->
            <div class="cart-summary">
                <h5>Ringkasan Belanja</h5>

                <div class="summary-row">
                    <span>Jumlah Produk</span>
                    <span><?= count($cart_items) ?> item</span>
                </div>

                <div class="summary-row">
                    <span>Total Harga</span>
                    <span>Rp <?= number_format($total_price,0,',','.') ?></span>
                </div>

                <div class="summary-row total">
                    <span>Total Pembayaran</span>
                    <span>Rp <?= number_format($total_price,0,',','.') ?></span>
                </div>

                <a href="<?= BASE_URL ?>user/checkout.php"
                   class="btn btn-warning checkout-btn">
                    <i class="fas fa-credit-card"></i> Lanjut ke Checkout
                </a>

                <a href="<?= BASE_URL ?>user/"
                   class="btn btn-outline-warning checkout-btn mt-2">
                    <i class="fas fa-shopping-bag"></i> Lanjut Belanja
                </a>
            </div>
        </div>

        <?php else: ?>
            <div class="alert alert-info">
                <i class="fas fa-info-circle"></i> Keranjang Anda kosong
            </div>
            <a href="<?= BASE_URL ?>user/" class="btn btn-warning">
                <i class="fas fa-shopping-bag"></i> Mulai Belanja
            </a>
        <?php endif; ?>
    </div>
</section>

<?php include '../includes/footer.php'; ?>
