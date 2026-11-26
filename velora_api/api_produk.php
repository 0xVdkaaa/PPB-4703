<?php
// Praktikum 11: REST API dengan JSON untuk membaca data barang/produk
// Dipakai aplikasi Flutter (dashboard) agar daftar produk dinamis
// mengikuti data di MySQL.
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
include 'koneksi.php';

$data = mysqli_query($koneksi, "select * from barang");
$data = mysqli_fetch_all($data, MYSQLI_ASSOC);
echo json_encode($data);
