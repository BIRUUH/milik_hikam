<?php
include 'includes/config.php';

$new_password = 'admin'; // Password yang ingin digunakan
$password_hash = password_hash($new_password, PASSWORD_DEFAULT);

echo "<h2>Update Admin Password</h2>";
echo "Password: $new_password<br>";
echo "Hash: $password_hash<br><br>";

// Update password admin
$update_query = "UPDATE admins SET password = '$password_hash' WHERE name = 'admin'";

if ($conn->query($update_query)) {
    echo "✅ <strong>Password admin berhasil diupdate!</strong><br><br>";
    echo "Username: <strong>admin</strong><br>";
    echo "Password: <strong>admin</strong><br><br>";
    echo "<a href='admin/login.php' class='btn btn-primary'>🔐 Login Admin</a>";
} else {
    echo "❌ Error: " . $conn->error;
}

// Cek apakah admin ada
$check = $conn->query("SELECT * FROM admins WHERE name = 'admin'");
if ($check->num_rows == 0) {
    echo "<br><br><strong>Admin tidak ditemukan! Membuat admin baru...</strong><br>";
    $insert = $conn->query("INSERT INTO admins (name, password) VALUES ('admin', '$password_hash')");
    if ($insert) {
        echo "✅ Admin baru berhasil dibuat!<br>";
        echo "<a href='admin/login.php'>Login sekarang</a>";
    } else {
        echo "❌ Error: " . $conn->error;
    }
}
?>
