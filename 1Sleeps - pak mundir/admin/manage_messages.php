<?php
include '../includes/config.php';

if (!isAdminLoggedIn()) {
    redirect(BASE_URL . 'admin/login.php');
}

$page_title = 'Manajemen Pesan - Admin Sleeps';

$success = '';

// ==========================
// HAPUS PESAN
// ==========================
if (isset($_GET['delete'])) {
    $message_id = (int)$_GET['delete'];
    if ($conn->query("DELETE FROM messages WHERE id = $message_id")) {
        $success = 'Pesan berhasil dihapus!';
    }
}

// ==========================
// AMBIL SEMUA PESAN
// (TANPA created_at)
// ==========================
$messages_result = $conn->query("
    SELECT m.*, u.name AS user_name
    FROM messages m
    LEFT JOIN users u ON m.user_id = u.id
    ORDER BY m.id DESC
");
?>

<?php include __DIR__ . '/admin_header.php'; ?>

<div class="container-fluid px-4 py-5">
    <h1 class="mb-5">
        <i class="fas fa-envelope"></i> Manajemen Pesan
    </h1>

    <?php if ($success): ?>
        <div class="alert alert-success alert-dismissible fade show">
            <i class="fas fa-check-circle"></i> <?= $success ?>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    <?php endif; ?>

    <div class="card">
        <div class="card-header bg-warning text-white">
            <h5 class="mb-0">
                <i class="fas fa-list"></i> Pesan Masuk
            </h5>
        </div>

        <div class="card-body table-responsive">
            <table class="table table-hover">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Nama</th>
                        <th>Email</th>
                        <th>No HP</th>
                        <th>Pesan</th>
                        <th>Aksi</th>
                    </tr>
                </thead>

                <tbody>
                    <?php while ($message = $messages_result->fetch_assoc()): ?>
                        <tr>
                            <td>#<?= $message['id'] ?></td>
                            <td><?= htmlspecialchars($message['name']) ?></td>
                            <td><?= htmlspecialchars($message['email']) ?></td>
                            <td><?= htmlspecialchars($message['number']) ?></td>
                            <td><?= substr($message['message'], 0, 50) ?>...</td>
                            <td>
                                <button class="btn btn-sm btn-info"
                                    data-bs-toggle="modal"
                                    data-bs-target="#msg<?= $message['id'] ?>">
                                    <i class="fas fa-eye"></i>
                                </button>

                                <a href="?delete=<?= $message['id'] ?>"
                                   class="btn btn-sm btn-danger"
                                   onclick="return confirm('Hapus pesan ini?')">
                                    <i class="fas fa-trash"></i>
                                </a>
                            </td>
                        </tr>

                        <!-- MODAL -->
                        <div class="modal fade" id="msg<?= $message['id'] ?>" tabindex="-1">
                            <div class="modal-dialog modal-lg">
                                <div class="modal-content">
                                    <div class="modal-header bg-warning text-white">
                                        <h5 class="modal-title">
                                            Pesan dari <?= htmlspecialchars($message['name']) ?>
                                        </h5>
                                        <button type="button" class="btn-close btn-close-white"
                                                data-bs-dismiss="modal"></button>
                                    </div>

                                    <div class="modal-body">
                                        <p><strong>Email:</strong> <?= $message['email'] ?></p>
                                        <p><strong>No HP:</strong> <?= $message['number'] ?></p>
                                        <hr>
                                        <p style="white-space: pre-wrap;">
                                            <?= htmlspecialchars($message['message']) ?>
                                        </p>
                                    </div>

                                    <div class="modal-footer">
                                        <button class="btn btn-secondary" data-bs-dismiss="modal">
                                            Tutup
                                        </button>
                                        <a href="mailto:<?= $message['email'] ?>"
                                           class="btn btn-warning">
                                            <i class="fas fa-reply"></i> Balas
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </div>

                    <?php endwhile; ?>
                </tbody>
            </table>
        </div>
    </div>
</div>

<?php include __DIR__ . '/admin_footer.php'; ?>
