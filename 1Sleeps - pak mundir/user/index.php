<?php
include '../includes/config.php';

if (!isUserLoggedIn()) {
    redirect(BASE_URL . 'user/login.php');
}

$page_title = 'Beranda - Sleeps';

// Search
$search = isset($_GET['search']) ? sanitize($_GET['search']) : '';
$search_condition = $search 
    ? "WHERE name LIKE '%$search%' OR details LIKE '%$search%'" 
    : '';

// Get products
$query = "SELECT * FROM products $search_condition ORDER BY id DESC";
$result = $conn->query($query);
?>

<link rel="stylesheet" href="../assets/style.css">
<script src="../assets/js/script.js"></script>

<?php include '../includes/header.php'; ?>

<!-- Hero Section -->
<section class="hero-section">
    <div class="container-fluid px-lg-5">
        <h1>Belanja Alat Tidur Berkualitas</h1>
        <p>Dapatkan kebutuhan sehari-hari dengan harga terbaik dan pengiriman cepat</p>

        <form method="GET" class="search-box">
            <input type="text" name="search"
                   placeholder="Cari produk (bantal, selimut, guling...)"
                   value="<?php echo htmlspecialchars($search); ?>">
            <button type="submit">
                <i class="fas fa-search"></i> Cari
            </button>
        </form>
    </div>
</section>

<!-- Products Section -->
<section class="py-5">
    <div class="container-fluid px-lg-5">
        <h2 class="mb-4">
            <?php echo $search 
                ? 'Hasil pencarian untuk "' . htmlspecialchars($search) . '"' 
                : 'Daftar Produk'; ?>
        </h2>

        <?php if ($result && $result->num_rows > 0): ?>
            <div class="row">
                <?php while ($product = $result->fetch_assoc()): ?>

                    <?php
                    // Gambar default jika kosong
                    $image = !empty($product['image_01']) 
                        ? '../uploads/products/' . $product['image_01'] 
                        : '../uploads/products/default.png';
                    ?>

                    <div class="col-lg-3 col-md-4 col-sm-6 mb-4">
                        <div class="product-card">

                            <div class="product-image">
                                <img src="<?php echo $image; ?>"
                                     alt="<?php echo htmlspecialchars($product['name']); ?>">
                                <span class="product-badge">Baru</span>
                            </div>

                            <div class="product-info">
                                <div class="product-name">
                                    <?php echo htmlspecialchars($product['name']); ?>
                                </div>

                                <div class="product-price">
                                    Rp <?php echo number_format($product['price'], 0, ',', '.'); ?>
                                </div>

                                <div class="product-details">
                                    <?php echo htmlspecialchars(substr($product['details'], 0, 60)); ?>...
                                </div>

                                <div class="product-actions">
                                    <button class="btn-add-cart"
                                            onclick="addToCart(<?php echo $product['id']; ?>)">
                                        <i class="fas fa-cart-plus"></i> Keranjang
                                    </button>

                                    <button class="btn-wishlist"
                                            onclick="addToWishlist(<?php echo $product['id']; ?>, this)">
                                        <i class="fas fa-heart"></i>
                                    </button>
                                </div>
                            </div>

                        </div>
                    </div>

                <?php endwhile; ?>
            </div>
        <?php else: ?>
            <div class="alert alert-info">
                <i class="fas fa-info-circle"></i> Produk tidak ditemukan.
            </div>
        <?php endif; ?>
    </div>
</section>

<?php include '../includes/footer.php'; ?>
