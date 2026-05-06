<?php
include 'includes/config.php';

// Reset admin password ke "admin" (password_hash)
$admin_hash = password_hash('admin', PASSWORD_DEFAULT);
$query = "UPDATE admins SET password = '$admin_hash' WHERE name = 'admin'";

if ($conn->query($query)) {
    echo "✅ Admin password sudah direset ke 'admin'<br>";
    echo "Username: admin<br>";
    echo "Password: admin<br><br>";
    echo "<a href='admin/login.php'>Klik di sini untuk login</a>";
} else {
    echo "❌ Error: " . $conn->error;
}

// Cek apakah admin ada
$check = $conn->query("SELECT * FROM admins WHERE name = 'admin'");
if ($check->num_rows == 0) {
    echo "<br><br>Admin belum ada, membuat admin baru...<br>";
    $insert = $conn->query("INSERT INTO admins (name, password) VALUES ('admin', '$admin_hash')");
    if ($insert) {
        echo "✅ Admin baru berhasil dibuat!<br>";
        echo "<a href='admin/login.php'>Login sekarang</a>";
    } else {
        echo "❌ Error: " . $conn->error;
    }
}
?>
