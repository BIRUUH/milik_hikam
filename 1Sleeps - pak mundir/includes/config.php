<?php
// Include guard untuk mencegah redeclaration
if (defined('CONFIG_LOADED')) {
    return;
}
define('CONFIG_LOADED', true);

// Database Configuration
// Use 127.0.0.1 to force TCP (avoid socket issues with "localhost")
define('DB_HOST', getenv('DB_HOST') ?: '127.0.0.1');
define('DB_USER', getenv('DB_USER') ?: 'root');
define('DB_PASS', getenv('DB_PASS') !== false ? getenv('DB_PASS') : '');
define('DB_NAME', getenv('DB_NAME') ?: 'sleeps');
define('DB_PORT', getenv('DB_PORT') ?: 3306);

// Create connection
$conn = new mysqli(DB_HOST, DB_USER, DB_PASS, DB_NAME, (int) DB_PORT);

// Check connection
if ($conn->connect_error) {
    $message = "Connection failed: " . $conn->connect_error . ". ";
    $message .= "Check MySQL service is running and port " . DB_PORT . " is correct.";
    die($message);
}

// Set charset to UTF-8
$conn->set_charset("utf8");

// Ensure password columns can store modern password hashes
$conn->query("ALTER TABLE admins MODIFY password VARCHAR(255)");
$conn->query("ALTER TABLE users MODIFY password VARCHAR(255)");

// Session start
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

// Base URL
define('BASE_URL', 'http://localhost/Sleeps/');
define('UPLOAD_DIR', $_SERVER['DOCUMENT_ROOT'] . '/Sleeps/uploads/');

// Hash password (saat register / tambah admin)
// ================= PASSWORD FUNCTIONS =================
if (!function_exists('hashPassword')) {
    function hashPassword($password) {
        return password_hash($password, PASSWORD_DEFAULT);
    }
}

if (!function_exists('verifyPassword')) {
    function verifyPassword($password, $hash) {
        return password_verify($password, $hash);
    }
}
// ======================================================



// Fungsi untuk sanitasi input
if (!function_exists('sanitize')) {
    function sanitize($data) {
        global $conn;
        return $conn->real_escape_string(trim($data));
    }
}

// Fungsi untuk redirect
if (!function_exists('redirect')) {
    function redirect($url) {
        header("Location: " . $url);
        exit();
    }
}

// Fungsi untuk check login user
if (!function_exists('isUserLoggedIn')) {
    function isUserLoggedIn() {
        return isset($_SESSION['user_id']);
    }
}

// Fungsi untuk check login admin
if (!function_exists('isAdminLoggedIn')) {
    function isAdminLoggedIn() {
        return isset($_SESSION['admin_id']);
    }
}
?>
