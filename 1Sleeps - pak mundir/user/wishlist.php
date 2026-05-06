<?php
include '../includes/config.php';

if (!isUserLoggedIn()) {
    redirect(BASE_URL . 'user/login.php');
}

$page_title = 'Wishlist - Sleeps';
$user_id = $_SESSION['user_id'];

// ============================
// DELETE WISHLIST
// ============================
if ($_SERVER['REQUEST_METHOD'] == 'POST' && isset($_POST['action']) && $_POST['action'] == 'delete') {
    $wishlist_id = (int)$_POST['wishlist_id'];
    $conn->query("
        DELETE FROM wishlist 
        WHERE id = $wishlist_id AND user_id = $user_id
    ");
    redirect(BASE_URL . 'user/wishlist.php');
}

// ============================
// AMBIL DATA WISHLIST
// ============================
$wishlist_query = "
    SELECT * FROM wishlist 
    WHERE user_id = $user_id 
    ORDER BY id DESC
";

$wishlist_result = $conn->query($wishlist_query);

/*
|--------------------------------------------------------------------------
| NORMALISASI DATA
|--------------------------------------------------------------------------
| Kalau hasil query berupa OBJECT → fetch ke array
| Kalau sudah ARRAY → langsung pakai
*/
$wishlist_items = [];

if ($wishlist_result instanceof mysqli_result) {
    while ($row = $wishlist_result->fetch_assoc()) {
        $wishlist_items[] = $row;
    }
} elseif (is_array($wishlist_result)) {
    $wishlist_items = $wishlist_result;
}
?>

<?php include '../includes/header.php'; ?>

<section style="min-height:500px;">
    <div class="container-fluid px-lg-5 py-5">
        <h2 class="mb-4">
            <i class="fas fa-heart"></i> Wishlist Saya
        </h2>

        <?php if (count($wishlist_items) > 0): ?>
            <div class="row">
                <?php foreach ($wishlist_items as $item): ?>
                    <div class="col-lg-3 col-md-4 col-sm-6 mb-4">
                        <div class="product-card">

                            <!-- GAMBAR -->
                            <div class="product-image">
                                <img src="<?= BASE_URL ?>uploads/products/<?= $item['image'] ?? 'placeholder.png' ?>"
                                     alt="<?= htmlspecialchars($item['name']) ?>">
                            </div>

                            <!-- INFO -->
                            <div class="product-info">
                                <h6 class="product-name">
                                    <?= htmlspecialchars($item['name']) ?>
                                </h6>

                                <p class="product-price">
                                    Rp <?= number_format($item['price'],0,',','.') ?>
                                </p>

                                <div class="product-actions">
                                    <button class="btn-add-cart"
                                            onclick="addToCart(<?= (int)$item['pid'] ?>)">
                                        <i class="fas fa-cart-plus"></i> Keranjang
                                    </button>

                                    <form method="POST" style="flex:1;">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="wishlist_id" value="<?= $item['id'] ?>">
                                        <button type="submit" class="btn-wishlist" style="width:100%;">
                                            <i class="fas fa-trash"></i>
                                        </button>
                                    </form>
                                </div>
                            </div>

                        </div>
                    </div>
                <?php endforeach; ?>
            </div>

        <?php else: ?>
            <div class="alert alert-info">
                <i class="fas fa-info-circle"></i> Wishlist Anda kosong
            </div>

            <a href="<?= BASE_URL ?>user/" class="btn btn-warning">
                <i class="fas fa-shopping-bag"></i> Mulai Belanja
            </a>
        <?php endif; ?>
    </div>
</section>

<?php include '../includes/footer.php'; ?>
