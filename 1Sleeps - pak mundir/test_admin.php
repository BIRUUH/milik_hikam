<?php
require 'includes/config.php';

$password = 'admin';
$hash = password_hash($password, PASSWORD_DEFAULT);

echo $hash;

$conn->query("DELETE FROM admins");
$conn->query("INSERT INTO admins (name, password) VALUES ('admin', '$hash')");
