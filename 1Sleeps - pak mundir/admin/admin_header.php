<?php
include '../includes/config.php';
$admin_display_name = $_SESSION['admin_name'] ?? 'Admin';
?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?php echo isset($page_title) ? $page_title : 'Admin Panel - Sleeps'; ?></title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="<?php echo BASE_URL; ?>assets/style.css">
</head>
<body>
    <div class="admin-sidebar">
        <div class="logo">
            <h4><i class="fas fa-cogs"></i> ADMIN</h4>
            <small>Sleeps</small>
        </div>
        
        <ul class="nav-list">
            <li><a href="<?php echo BASE_URL; ?>admin/" <?php echo (strpos($_SERVER['REQUEST_URI'], 'admin/index') !== false || strpos($_SERVER['REQUEST_URI'], 'admin/?') !== false) ? 'class="active"' : ''; ?>>
                <i class="fas fa-home"></i> Dashboard
            </a></li>
            <li><a href="<?php echo BASE_URL; ?>admin/manage_products.php" <?php echo strpos($_SERVER['REQUEST_URI'], 'manage_products') !== false ? 'class="active"' : ''; ?>>
                <i class="fas fa-box"></i> Manajemen Produk
            </a></li>
            <li><a href="<?php echo BASE_URL; ?>admin/manage_orders.php" <?php echo strpos($_SERVER['REQUEST_URI'], 'manage_orders') !== false ? 'class="active"' : ''; ?>>
                <i class="fas fa-shopping-bag"></i> Manajemen Pesanan
            </a></li>
            <li><a href="<?php echo BASE_URL; ?>admin/manage_messages.php" <?php echo strpos($_SERVER['REQUEST_URI'], 'manage_messages') !== false ? 'class="active"' : ''; ?>>
                <i class="fas fa-envelope"></i> Pesan Masuk
            </a></li>
            <li class="admin-logout">
                <a class="logout-link" href="<?php echo BASE_URL; ?>admin/logout.php">
                    <i class="fas fa-sign-out-alt"></i> Logout
                </a>
            </li>
        </ul>
    </div>
    
    <div class="admin-content">
        <div class="admin-top-bar">
            <h3 class="admin-brand">Sleeps</h3>
            <div>
                <span><i class="fas fa-user-circle"></i> <?php echo htmlspecialchars($admin_display_name); ?></span>
            </div>
        </div>
