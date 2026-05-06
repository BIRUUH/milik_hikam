<?php
include 'includes/config.php';

echo "<h2>Fix Wishlist Table</h2>";

// Check if added_at column exists
$result = $conn->query("DESCRIBE wishlist");
$columns = [];
while ($row = $result->fetch_assoc()) {
    $columns[] = $row['Field'];
}

if (in_array('added_at', $columns)) {
    echo "✅ Column 'added_at' sudah ada di table wishlist<br>";
} else {
    echo "❌ Column 'added_at' tidak ada, menambahkan...<br>";
    $alter = $conn->query("ALTER TABLE wishlist ADD COLUMN added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP");
    if ($alter) {
        echo "✅ Column 'added_at' berhasil ditambahkan!<br>";
    } else {
        echo "❌ Error: " . $conn->error . "<br>";
    }
}

// Check cart table too
$result = $conn->query("DESCRIBE cart");
$columns = [];
while ($row = $result->fetch_assoc()) {
    $columns[] = $row['Field'];
}

if (in_array('added_at', $columns)) {
    echo "✅ Column 'added_at' sudah ada di table cart<br>";
} else {
    echo "❌ Column 'added_at' tidak ada di cart, menambahkan...<br>";
    $alter = $conn->query("ALTER TABLE cart ADD COLUMN added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP");
    if ($alter) {
        echo "✅ Column 'added_at' berhasil ditambahkan ke cart!<br>";
    } else {
        echo "❌ Error: " . $conn->error . "<br>";
    }
}

echo "<br><a href='user/wishlist.php'>Coba Wishlist Sekarang</a>";
?>
