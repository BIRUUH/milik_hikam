<?php
include '../includes/config.php';

if (!isAdminLoggedIn()) {
    redirect(BASE_URL . 'admin/login.php');
}

session_destroy();
redirect(BASE_URL . 'admin/login.php');
?>
