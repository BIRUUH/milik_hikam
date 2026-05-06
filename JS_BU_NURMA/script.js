// Aktifkan tombol cetak struk hanya jika pembayaran sukses
function updateCetakStrukButton() {
    const btn = document.getElementById('btnCetakStruk');
    btn.disabled = !pembayaranSukses;
}
/* ===================================
   APLIKASI KASIR - JAVASCRIPT
   Project JavaScript Kelas XI RPL
   =================================== */

// ========== VARIABEL GLOBAL ==========
// Array untuk menyimpan data belanja
let daftarBelanja = [];
// Data stok barang (contoh, bisa dikembangkan dengan database)
let stokBarang = {};
let pembayaranSukses = false;
let dataPembayaran = {
    metode: '',
    nominal: 0,
    kembalian: 0
};

// ========== FUNGSI UTAMA ==========

/**
 * Fungsi untuk menambah barang ke daftar belanja
 * Menggunakan getElementById untuk mengambil nilai input
 */
function tambahBarang(event) {
    // Mencegah form submit default
    event.preventDefault();

    // Mengambil nilai dari input menggunakan getElementById
    const namaBarang = document.getElementById('namaBarang').value;
    const hargaBarang = parseInt(document.getElementById('hargaBarang').value);
    const jumlahBarang = parseInt(document.getElementById('jumlahBarang').value);

    // Validasi input - pastikan semua field terisi
    if (namaBarang === '' || isNaN(hargaBarang) || isNaN(jumlahBarang)) {
        alert('Mohon lengkapi semua data barang!');
        return;
    }

    // Validasi harga dan jumlah harus lebih dari 0
    if (hargaBarang <= 0 || jumlahBarang <= 0) {
        alert('Harga dan jumlah harus lebih dari 0!');
        return;
    }

    // Cek stok (jika sudah pernah dimasukkan, stok bertambah)
    if (!stokBarang[namaBarang]) {
        stokBarang[namaBarang] = 100; // Default stok awal 100, bisa diubah
    }

    // Membuat objek barang baru
    const barang = {
        id: Date.now(), // ID unik menggunakan timestamp
        nama: namaBarang,
        harga: hargaBarang,
        jumlah: jumlahBarang,
        subtotal: hargaBarang * jumlahBarang // Menghitung subtotal
    };

    // Menambahkan barang ke array daftarBelanja
    daftarBelanja.push(barang);

    // Reset form setelah menambah barang
    document.getElementById('formBarang').reset();
    document.getElementById('jumlahBarang').value = 1; // Set default jumlah ke 1

    // Update tampilan
    tampilkanDaftarBelanja();
    hitungTotal();
    pembayaranSukses = false;
    resetPembayaran();
    updateCetakStrukButton();
}

/**
 * Fungsi untuk menampilkan daftar belanja di tabel
 * Menggunakan looping untuk iterasi array
 */
function tampilkanDaftarBelanja() {
    const tbody = document.getElementById('daftarBelanja');
    const emptyState = document.getElementById('emptyState');
    const table = document.getElementById('tabelBelanja');

    // Kosongkan isi tabel
    tbody.innerHTML = '';

    // Cek apakah daftar belanja kosong
    if (daftarBelanja.length === 0) {
        emptyState.style.display = 'block';
        table.style.display = 'none';
        return;
    }

    // Tampilkan tabel jika ada data
    emptyState.style.display = 'none';
    table.style.display = 'table';

    // Looping untuk menampilkan setiap barang
    for (let i = 0; i < daftarBelanja.length; i++) {
        const barang = daftarBelanja[i];
        const row = document.createElement('tr');

        // Membuat isi baris tabel
        row.innerHTML = `
            <td>${i + 1}</td>
            <td>${barang.nama}</td>
            <td>${formatRupiah(barang.harga)}</td>
            <td>${barang.jumlah}</td>
            <td>${formatRupiah(barang.subtotal)}</td>
            <td>
                <button class="btn btn-danger" onclick="hapusBarang(${barang.id})">Hapus</button>
            </td>
        `;

        tbody.appendChild(row);
    }
}

/**
 * Fungsi untuk menghapus barang dari daftar
 * Menggunakan filter untuk menghapus item dari array
 */
    // Konfirmasi sebelum menghapus
    if (confirm('Apakah Anda yakin ingin menghapus barang ini?')) {
        // Filter array untuk menghapus barang dengan ID tertentu
        daftarBelanja = daftarBelanja.filter(function(barang) {
            return barang.id !== id;
        });

        // Update tampilan
        tampilkanDaftarBelanja();
        hitungTotal();
        pembayaranSukses = false;
        resetPembayaran();
        updateCetakStrukButton();
    }
}

/**
 * Fungsi untuk menghitung total belanja
 * Menggunakan operasi aritmatika dan logika if/else untuk diskon
 */
function hitungTotal() {
    let subtotal = 0;

    // Menghitung subtotal dengan looping
    for (let i = 0; i < daftarBelanja.length; i++) {
        subtotal += daftarBelanja[i].subtotal;
    }

    // Variabel untuk diskon dan pajak
    let diskon = 0;
    let pajak = 0;
    let totalBayar = 0;

    // Logika if/else untuk diskon
    // Diskon 10% jika belanja lebih dari Rp 100.000
    if (subtotal > 100000) {
        diskon = subtotal * 0.10; // Diskon 10%
        document.getElementById('diskonRow').style.display = 'flex';
    } else {
        diskon = 0;
        document.getElementById('diskonRow').style.display = 'none';
    }

    // Hitung subtotal setelah diskon
    const subtotalSetelahDiskon = subtotal - diskon;

    // Hitung pajak PPN 11%
    pajak = subtotalSetelahDiskon * 0.11;

    // Hitung total bayar
    totalBayar = subtotalSetelahDiskon + pajak;

    // Tampilkan hasil perhitungan
    document.getElementById('subtotal').textContent = formatRupiah(subtotal);
    document.getElementById('diskon').textContent = '- ' + formatRupiah(diskon);
    document.getElementById('pajak').textContent = formatRupiah(pajak);
    document.getElementById('totalBayar').textContent = formatRupiah(totalBayar);
}

/**
 * Fungsi untuk format angka ke format Rupiah
 * Contoh: 50000 menjadi "Rp 50.000"
 */
function formatRupiah(angka) {
    // Menggunakan toLocaleString untuk format Indonesia
    return 'Rp ' + angka.toLocaleString('id-ID');
}

/**
 * Fungsi untuk reset semua data
 */
    // Konfirmasi sebelum reset
    if (confirm('Apakah Anda yakin ingin menghapus semua data?')) {
        // Kosongkan array
        daftarBelanja = [];
        pembayaranSukses = false;
        resetPembayaran();
        updateCetakStrukButton();
        // Reset form
        document.getElementById('formBarang').reset();
        document.getElementById('jumlahBarang').value = 1;
        // Update tampilan
        tampilkanDaftarBelanja();
        hitungTotal();
    }
}

/**
 * Fungsi untuk mencetak struk
 * Menampilkan modal dengan detail struk belanja
 */
    // Cek apakah pembayaran sudah dilakukan
    if (!pembayaranSukses) {
        alert('Silakan lakukan pembayaran terlebih dahulu!');
        return;
    }
    if (daftarBelanja.length === 0) {
        alert('Tidak ada barang untuk dicetak!');
        return;
    }
// ========== PEMBAYARAN ==========
    event.preventDefault();
    if (daftarBelanja.length === 0) {
        alert('Masukkan barang ke keranjang terlebih dahulu!');
        return;
    }
    const metode = document.getElementById('metodePembayaran').value;
    const nominal = parseInt(document.getElementById('nominalUang').value);
    const totalBayar = hitungTotalBayar();
    if (!metode) {
        alert('Pilih metode pembayaran!');
        return;
    }
    if (isNaN(nominal) || nominal < totalBayar) {
        alert('Nominal uang tidak cukup!');
        return;
    }
    // Hitung kembalian
    let kembalian = nominal - totalBayar;
    if (kembalian < 0) kembalian = 0;
    document.getElementById('kembalian').value = formatRupiah(kembalian);
    pembayaranSukses = true;
    dataPembayaran = { metode, nominal, kembalian };
    // Kurangi stok barang setelah pembayaran
    for (let i = 0; i < daftarBelanja.length; i++) {
        const barang = daftarBelanja[i];
        stokBarang[barang.nama] -= barang.jumlah;
    }
    updateCetakStrukButton();
    alert('Pembayaran berhasil! Silakan cetak struk.');
}

    document.getElementById('formPembayaran').reset();
    document.getElementById('kembalian').value = 'Rp 0';
    updateCetakStrukButton();
}

function hitungTotalBayar() {
    let subtotal = 0;
    for (let i = 0; i < daftarBelanja.length; i++) {
        subtotal += daftarBelanja[i].subtotal;
    }
    let diskon = subtotal > 100000 ? subtotal * 0.10 : 0;
    let subtotalSetelahDiskon = subtotal - diskon;
    let pajak = subtotalSetelahDiskon * 0.11;
    return Math.round(subtotalSetelahDiskon + pajak);
}

    // Ambil data untuk struk
    const subtotal = hitungSubtotal();
    const diskon = subtotal > 100000 ? subtotal * 0.10 : 0;
    const subtotalSetelahDiskon = subtotal - diskon;
    const pajak = subtotalSetelahDiskon * 0.11;
    const totalBayar = subtotalSetelahDiskon + pajak;

    // Buat isi struk
    let strukHTML = `
        <div class="struk-header">
            <h3>TOKO SERBA RPL</h3>
            <p>Jl. Panglima Sudirman Gang 10</p>
            <p>${getTanggalWaktu()}</p>
        </div>
        <div class="struk-items">
    `;

    // Looping untuk item struk
    for (let i = 0; i < daftarBelanja.length; i++) {
        const barang = daftarBelanja[i];
        strukHTML += `
            <div class="struk-item">
                <span>${barang.nama}</span>
                <span>${formatRupiah(barang.subtotal)}</span>
            </div>
            <div class="struk-item-detail">
                ${barang.jumlah} x ${formatRupiah(barang.harga)}
            </div>
        `;
    }

    strukHTML += `
        </div>
        <div class="struk-summary">
            <div class="struk-row">
                <span>Subtotal</span>
                <span>${formatRupiah(subtotal)}</span>
            </div>
    `;

    // Tampilkan diskon jika ada
    if (diskon > 0) {
        strukHTML += `
            <div class="struk-row">
                <span>Diskon 10%</span>
                <span>- ${formatRupiah(diskon)}</span>
            </div>
        `;
    }

    strukHTML += `
            <div class="struk-row">
                <span>PPN 11%</span>
                <span>${formatRupiah(pajak)}</span>
            </div>
            <div class="struk-row total">
                <span>TOTAL</span>
                <span>${formatRupiah(totalBayar)}</span>
            </div>
        </div>
        <div class="struk-footer">
            <p>Terima Kasih</p>
            <p>Selamat Berbelanja Kembali</p>
        </div>
    `;

    // Tampilkan struk di modal
    document.getElementById('struk').innerHTML = strukHTML;
    document.getElementById('modalStruk').classList.add('active');
}

/**
 * Fungsi untuk menghitung subtotal (helper)
 */
function hitungSubtotal() {
    let total = 0;
    for (let i = 0; i < daftarBelanja.length; i++) {
        total += daftarBelanja[i].subtotal;
    }
    return total;
}

/**
 * Fungsi untuk mendapatkan tanggal dan waktu saat ini
 */
function getTanggalWaktu() {
    const now = new Date();
    const options = {
        day: '2-digit',
        month: '2-digit',
        year: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
    };
    return now.toLocaleDateString('id-ID', options);
}

/**
 * Fungsi untuk menutup modal struk
 */
function tutupStruk() {
    document.getElementById('modalStruk').classList.remove('active');
}

/**
 * Fungsi untuk menyimpan struk sebagai PDF
 * Menggunakan window.print() dengan styling khusus
 */
function simpanPDF() {
    // Ambil elemen struk
    const strukElement = document.getElementById('struk');
    
    // Buat window baru untuk print
    const printWindow = window.open('', '_blank');
    
    // Buat konten HTML untuk print
    printWindow.document.write(`
        <!DOCTYPE html>
        <html>
        <head>
            <title>Struk Belanja - Toko Serba Ada</title>
            <style>
                body {
                    font-family: 'Courier New', monospace;
                    padding: 20px;
                    max-width: 300px;
                    margin: 0 auto;
                }
                .struk {
                    background: white;
                    padding: 20px;
                    border: 1px dashed #ccc;
                }
                .struk-header {
                    text-align: center;
                    border-bottom: 1px dashed #999;
                    padding-bottom: 12px;
                    margin-bottom: 12px;
                }
                .struk-header h3 {
                    font-size: 1.1rem;
                    margin: 0 0 4px 0;
                }
                .struk-header p {
                    font-size: 0.8rem;
                    color: #666;
                    margin: 2px 0;
                }
                .struk-items {
                    margin-bottom: 12px;
                }
                .struk-item {
                    display: flex;
                    justify-content: space-between;
                    font-size: 0.85rem;
                    padding: 4px 0;
                }
                .struk-item-detail {
                    font-size: 0.75rem;
                    color: #666;
                    padding-left: 10px;
                }
                .struk-summary {
                    border-top: 1px dashed #999;
                    padding-top: 12px;
                }
                .struk-row {
                    display: flex;
                    justify-content: space-between;
                    font-size: 0.85rem;
                    padding: 4px 0;
                }
                .struk-row.total {
                    font-weight: bold;
                    font-size: 1rem;
                    border-top: 1px dashed #999;
                    margin-top: 8px;
                    padding-top: 8px;
                }
                .struk-footer {
                    text-align: center;
                    margin-top: 16px;
                    padding-top: 12px;
                    border-top: 1px dashed #999;
                    font-size: 0.8rem;
                    color: #666;
                }
                @media print {
                    body { padding: 0; }
                }
            </style>
        </head>
        <body>
            <div class="struk">
                ${strukElement.innerHTML}
            </div>
            <script>
                window.onload = function() {
                    window.print();
                    window.onafterprint = function() {
                        window.close();
                    }
                }
            <\/script>
        </body>
        </html>
    `);
    
    printWindow.document.close();
}

// ========== EVENT LISTENER ==========

// Event listener untuk form submit
document.getElementById('formBarang').addEventListener('submit', tambahBarang);
document.getElementById('formPembayaran').addEventListener('submit', prosesPembayaran);

// Event listener untuk menutup modal ketika klik di luar modal
document.getElementById('modalStruk').addEventListener('click', function(event) {
    if (event.target === this) {
        tutupStruk();
    }
});

// Inisialisasi tampilan saat halaman dimuat
    tampilkanDaftarBelanja();
    hitungTotal();
    resetPembayaran();
    updateCetakStrukButton();
});
