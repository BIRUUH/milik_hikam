<?php
// Pastikan session aktif
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

include 'config.php';

// Count cart items
$cart_count = 0;
$wishlist_count = 0;

if (isUserLoggedIn()) {
    $user_id = $_SESSION['user_id'];
    $display_name = $_SESSION['user_name'] ?? '';

    if ($display_name === '' || strtolower($display_name) === 'user') {
        $user_query = $conn->query("SELECT name FROM users WHERE id = '$user_id' LIMIT 1");
        if ($user_query && $user_query->num_rows > 0) {
            $user_row = $user_query->fetch_assoc();
            $display_name = $user_row['name'] ?? 'User';
            $_SESSION['user_name'] = $display_name;
        } else {
            $display_name = 'User';
        }
    }

    // Count cart items
    $cart_query = $conn->query("SELECT SUM(quantity) as total FROM cart WHERE user_id = '$user_id'");
    $cart_result = $cart_query->fetch_assoc();
    $cart_count = $cart_result['total'] ?? 0;

    // Count wishlist items
    $wishlist_query = $conn->query("SELECT COUNT(*) as total FROM wishlist WHERE user_id = '$user_id'");
    $wishlist_result = $wishlist_query->fetch_assoc();
    $wishlist_count = $wishlist_result['total'] ?? 0;
}
?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?php echo isset($page_title) ? $page_title : 'Sleeps'; ?></title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="<?php echo BASE_URL; ?>assets/style.css">
</head>
<body>
    <!-- Navigation -->
    <nav class="navbar navbar-expand-lg navbar-dark border-bottom">
        <div class="container-fluid px-lg-5">
            <a class="navbar-brand fw-bold" href="<?php echo BASE_URL; ?>user/">
                <i class="fas fa-shopping-bag"></i> Sleeps
            </a>

            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                <span class="navbar-toggler-icon"></span>
            </button>

            <div class="collapse navbar-collapse" id="navbarNav">
                <ul class="navbar-nav ms-auto align-items-center">
                    <li class="nav-item">
                        <a class="nav-link" href="<?php echo BASE_URL; ?>user/">Home</a>
                    </li>

                    <?php if (isUserLoggedIn()): ?>
                        <li class="nav-item">
                            <a class="nav-link position-relative" href="<?php echo BASE_URL; ?>user/wishlist.php">
                                <i class="fas fa-heart"></i> Wishlist
                                <?php if ($wishlist_count > 0): ?>
                                    <span class="badge bg-danger position-absolute" style="font-size: 10px; top: -5px; right: -10px;">
                                        <?php echo $wishlist_count; ?>
                                    </span>
                                <?php endif; ?>
                            </a>
                        </li>

                        <li class="nav-item">
                            <a class="nav-link position-relative" href="<?php echo BASE_URL; ?>user/cart.php">
                                <i class="fas fa-shopping-cart"></i> Keranjang
                                <?php if ($cart_count > 0): ?>
                                    <span class="badge bg-danger position-absolute" style="font-size: 10px; top: -5px; right: -10px;">
                                        <?php echo $cart_count; ?>
                                    </span>
                                <?php endif; ?>
                            </a>
                        </li>

                        <li class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle" href="#" id="userDropdown" role="button" data-bs-toggle="dropdown">
                                <i class="fas fa-user-circle"></i>
                                <?php echo htmlspecialchars($display_name); ?>
                            </a>
                            <ul class="dropdown-menu" aria-labelledby="userDropdown">
                                <li><a class="dropdown-item" href="<?php echo BASE_URL; ?>user/profile.php">Profil Saya</a></li>
                                <li><a class="dropdown-item" href="<?php echo BASE_URL; ?>user/orders.php">Pesanan Saya</a></li>
                                <li><a class="dropdown-item" href="<?php echo BASE_URL; ?>user/contact.php">Hubungi Kami</a></li>
                                <li><hr class="dropdown-divider"></li>
                                <li><a class="dropdown-item logout-link" href="<?php echo BASE_URL; ?>user/logout.php">Logout</a></li>
                            </ul>
                        </li>
                    <?php else: ?>
                        <li class="nav-item">
                            <a class="nav-link btn btn-outline-warning ms-2" href="<?php echo BASE_URL; ?>user/login.php">Login</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link btn btn-warning ms-2" href="<?php echo BASE_URL; ?>user/register.php">Register</a>
                        </li>
                    <?php endif; ?>
                </ul>
            </div>
        </div>
    </nav>
</body>
</html>
