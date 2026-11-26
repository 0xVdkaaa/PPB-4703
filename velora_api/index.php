<?php
// Praktikum 11: Halaman admin web sederhana (seperti myadmin_contoh)
// Menampilkan data barang dari MySQL; data yang sama dibaca aplikasi
// Flutter melalui REST API api_produk.php.
include 'koneksi.php';
$data = mysqli_query($koneksi, "select * from barang");
?>
<!DOCTYPE html>
<html>
<head>
    <title>Velora Admin - Data Barang</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; }
        table { border-collapse: collapse; width: 100%; }
        th, td { border: 1px solid #ccc; padding: 8px; text-align: left; }
        th { background: #0F766E; color: #fff; }
    </style>
</head>
<body>
    <h1>Velora Admin</h1>
    <h2>Data Barang</h2>
    <table>
        <tr>
            <th>KdBrg</th>
            <th>Nama Barang</th>
            <th>Harga Beli</th>
            <th>Harga Jual</th>
            <th>Stok</th>
        </tr>
        <?php while ($row = mysqli_fetch_assoc($data)) { ?>
        <tr>
            <td><?= $row['kdbrg'] ?></td>
            <td><?= $row['nmbrg'] ?></td>
            <td><?= $row['hrgbeli'] ?></td>
            <td><?= $row['hrgjual'] ?></td>
            <td><?= $row['stok'] ?></td>
        </tr>
        <?php } ?>
    </table>
    <p>REST API JSON: <a href="api_produk.php">api_produk.php</a></p>
</body>
</html>
