<?php
include '../includes/config.php';

if (!isUserLoggedIn()) {
    redirect(BASE_URL . 'user/login.php');
}

session_destroy();
redirect(BASE_URL . 'user/login.php');
?>
