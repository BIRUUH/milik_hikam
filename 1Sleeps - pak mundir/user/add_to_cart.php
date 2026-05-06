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

// Check if product already in cart
$check_query = "SELECT id, quantity FROM cart WHERE user_id = $user_id AND pid = $product_id LIMIT 1";
$check_result = $conn->query($check_query);

if ($check_result->num_rows > 0) {
    // Update quantity
    $cart = $check_result->fetch_assoc();
    $new_quantity = $cart['quantity'] + 1;
    $update_query = "UPDATE cart SET quantity = $new_quantity WHERE id = {$cart['id']}";
    
    if ($conn->query($update_query)) {
        echo json_encode(['success' => true, 'message' => 'Jumlah produk di keranjang ditambah']);
    } else {
        echo json_encode(['success' => false, 'message' => 'Gagal menambahkan ke keranjang']);
    }
} else {
    // Insert new cart item
    $insert_query = "INSERT INTO cart (user_id, pid, name, price, quantity, image) 
                     VALUES ($user_id, $product_id, '{$product['name']}', {$product['price']}, 1, '{$product['image_01']}')";
    
    if ($conn->query($insert_query)) {
        echo json_encode(['success' => true, 'message' => 'Produk ditambahkan ke keranjang']);
    } else {
        echo json_encode(['success' => false, 'message' => 'Gagal menambahkan ke keranjang']);
    }
}
?>
