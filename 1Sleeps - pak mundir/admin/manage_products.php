<?php
include '../includes/config.php';

if (!isAdminLoggedIn()) {
    redirect(BASE_URL . 'admin/login.php');
}

$page_title = 'Manajemen Produk - Admin Sleeps';

$error = '';
$success = '';

// =======================
// ADD PRODUCT
// =======================
if ($_SERVER['REQUEST_METHOD'] === 'POST' && $_POST['action'] === 'add') {

    $name    = sanitize($_POST['name']);
    $details = sanitize($_POST['details']);
    $price   = (int) $_POST['price'];

    if (!$name || !$details || $price <= 0) {
        $error = 'Semua field wajib diisi!';
    } else {

        $image_01 = '';

        if (!empty($_FILES['image']['name'])) {

            $allowed = ['jpg','jpeg','png'];
            $ext = strtolower(pathinfo($_FILES['image']['name'], PATHINFO_EXTENSION));

            if (!in_array($ext, $allowed)) {
                $error = 'Format gambar harus JPG / JPEG / PNG';
            } else {

                $image_01 = 'product_' . time() . '.' . $ext;
                $target   = '../uploads/products/' . $image_01;

                move_uploaded_file($_FILES['image']['tmp_name'], $target);
            }
        }

        if (!$error) {
            $conn->query("INSERT INTO products (name, details, price, image_01)
                          VALUES ('$name', '$details', $price, '$image_01')");
            $success = 'Produk berhasil ditambahkan!';
        }
    }
}

// =======================
// UPDATE PRODUCT
// =======================
if ($_SERVER['REQUEST_METHOD'] === 'POST' && $_POST['action'] === 'update') {

    $id      = (int) $_POST['product_id'];
    $name    = sanitize($_POST['name']);
    $details = sanitize($_POST['details']);
    $price   = (int) $_POST['price'];

    $conn->query("UPDATE products 
                  SET name='$name', details='$details', price=$price 
                  WHERE id=$id");

    // Jika upload gambar baru
    if (!empty($_FILES['image']['name'])) {

        $old = $conn->query("SELECT image_01 FROM products WHERE id=$id")->fetch_assoc();
        if ($old && $old['image_01']) {
            @unlink('../uploads/products/' . $old['image_01']);
        }

        $ext = strtolower(pathinfo($_FILES['image']['name'], PATHINFO_EXTENSION));
        $new_img = 'product_' . time() . '.' . $ext;

        move_uploaded_file($_FILES['image']['tmp_name'], '../uploads/products/' . $new_img);

        $conn->query("UPDATE products SET image_01='$new_img' WHERE id=$id");
    }

    $success = 'Produk berhasil diperbarui!';
}

// =======================
// DELETE PRODUCT
// =======================
if (isset($_GET['delete'])) {

    $id = (int) $_GET['delete'];

    $img = $conn->query("SELECT image_01 FROM products WHERE id=$id")->fetch_assoc();
    if ($img && $img['image_01']) {
        @unlink('../uploads/products/' . $img['image_01']);
    }

    $conn->query("DELETE FROM products WHERE id=$id");
    $success = 'Produk berhasil dihapus!';
}

// =======================
// GET PRODUCTS
// =======================
$products = $conn->query("SELECT * FROM products ORDER BY id DESC");
?>

<?php include './admin_header.php'; ?>

<div class="container-fluid px-4 py-5">
    <h1 class="mb-4"><i class="fas fa-box"></i> Manajemen Produk</h1>

    <?php if ($error): ?>
        <div class="alert alert-danger"><?= $error ?></div>
    <?php endif; ?>

    <?php if ($success): ?>
        <div class="alert alert-success"><?= $success ?></div>
    <?php endif; ?>

    <button class="btn btn-warning mb-3" data-bs-toggle="modal" data-bs-target="#addModal">
        <i class="fas fa-plus"></i> Tambah Produk
    </button>

    <div class="card">
        <div class="card-header bg-warning text-white">Daftar Produk</div>
        <div class="card-body table-responsive">
            <table class="table table-hover align-middle">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Nama</th>
                        <th>Harga</th>
                        <th>Keterangan</th>
                        <th>Gambar</th>
                        <th>Aksi</th>
                    </tr>
                </thead>
                <tbody>
                <?php while ($p = $products->fetch_assoc()): ?>
                    <tr>
                        <td>#<?= $p['id'] ?></td>
                        <td><?= $p['name'] ?></td>
                        <td>Rp <?= number_format($p['price'],0,',','.') ?></td>
                        <td><?= substr($p['details'],0,40) ?>...</td>
                        <td>
                            <?php if ($p['image_01']): ?>
                                <img src="../uploads/products/<?= $p['image_01'] ?>" width="70" class="rounded">
                            <?php else: ?>
                                -
                            <?php endif; ?>
                        </td>
                        <td>
                            <button class="btn btn-info btn-sm editBtn"
                                data-bs-toggle="modal"
                                data-bs-target="#editModal"
                                data-id="<?= $p['id'] ?>"
                                data-name="<?= htmlspecialchars($p['name']) ?>"
                                data-details="<?= htmlspecialchars($p['details']) ?>"
                                data-price="<?= $p['price'] ?>">
                                Edit
                            </button>
                            <a href="?delete=<?= $p['id'] ?>" class="btn btn-danger btn-sm"
                               onclick="return confirm('Hapus produk ini?')">Hapus</a>
                        </td>
                    </tr>
                <?php endwhile; ?>
                </tbody>
            </table>
        </div>
    </div>
</div>

<!-- ADD MODAL -->
<div class="modal fade" id="addModal">
    <div class="modal-dialog">
        <form method="POST" enctype="multipart/form-data" class="modal-content">
            <input type="hidden" name="action" value="add">

            <div class="modal-header bg-warning text-white">
                <h5>Tambah Produk</h5>
                <button class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>

            <div class="modal-body">
                <input class="form-control mb-2" name="name" placeholder="Nama Produk" required>
                <textarea class="form-control mb-2" name="details" placeholder="Keterangan" required></textarea>
                <input class="form-control mb-2" type="number" name="price" placeholder="Harga" required>
                <input class="form-control" type="file" name="image" accept="image/*" required>
            </div>

            <div class="modal-footer">
                <button class="btn btn-warning">Simpan</button>
            </div>
        </form>
    </div>
</div>

<!-- EDIT MODAL -->
<div class="modal fade" id="editModal">
    <div class="modal-dialog">
        <form method="POST" enctype="multipart/form-data" class="modal-content">
            <input type="hidden" name="action" value="update">
            <input type="hidden" name="product_id" id="edit_id">

            <div class="modal-header bg-warning text-white">
                <h5>Edit Produk</h5>
                <button class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>

            <div class="modal-body">
                <input class="form-control mb-2" name="name" id="edit_name" required>
                <textarea class="form-control mb-2" name="details" id="edit_details" required></textarea>
                <input class="form-control mb-2" type="number" name="price" id="edit_price" required>
                <input class="form-control" type="file" name="image" accept="image/*">
            </div>

            <div class="modal-footer">
                <button class="btn btn-warning">Update</button>
            </div>
        </form>
    </div>
</div>

<script>
document.querySelectorAll('.editBtn').forEach(btn => {
    btn.addEventListener('click', function () {
        edit_id.value = this.dataset.id;
        edit_name.value = this.dataset.name;
        edit_details.value = this.dataset.details;
        edit_price.value = this.dataset.price;
    });
});
</script>

<?php include './admin_footer.php'; ?>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
