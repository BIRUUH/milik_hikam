<?php
include '../includes/config.php';

header('Content-Type: application/json');

if (!isUserLoggedIn()) {
    echo json_encode(['success' => false, 'message' => 'Silahkan login terlebih dahulu']);
    exit;
}

if ($_SERVER['REQUEST_METHOD'] != 'POST') {
    echo json_encode(['success' => false, 'message' => 'Invalid request']);
    exit;
}

$user_id = $_SESSION['user_id'];
$product_id = isset($_POST['product_id']) ? (int)$_POST['product_id'] : 0;

if ($product_id <= 0) {
    echo json_encode(['success' => false, 'message' => 'Produk tidak valid']);
    exit;
}

// Get product data
$product_query = "SELECT id, name, price, image_01 FROM products WHERE id = $product_id LIMIT 1";
$product_result = $conn->query($product_query);

if ($product_result->num_rows == 0) {
    echo json_encode(['success' => false, 'message' => 'Produk tidak ditemukan']);
    exit;
}

$product = $product_result->fetch_assoc();

// Check if product already in wishlist
$check_query = "SELECT id FROM wishlist WHERE user_id = $user_id AND pid = $product_id LIMIT 1";
$check_result = $conn->query($check_query);

if ($check_result->num_rows > 0) {
    // Remove from wishlist
    $delete_query = "DELETE FROM wishlist WHERE user_id = $user_id AND pid = $product_id";
    
    if ($conn->query($delete_query)) {
        echo json_encode(['success' => true, 'message' => 'Produk dihapus dari wishlist']);
    } else {
        echo json_encode(['success' => false, 'message' => 'Gagal menghapus dari wishlist']);
    }
} else {
    // Add to wishlist
    $insert_query = "INSERT INTO wishlist (user_id, pid, name, price, image) 
                     VALUES ($user_id, $product_id, '{$product['name']}', {$product['price']}, '{$product['image_01']}')";
    
    if ($conn->query($insert_query)) {
        echo json_encode(['success' => true, 'message' => 'Produk ditambahkan ke wishlist']);
    } else {
        echo json_encode(['success' => false, 'message' => 'Gagal menambahkan ke wishlist']);
    }
}
?>
