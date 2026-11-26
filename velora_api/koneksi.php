<?php
// Praktikum 11: Koneksi database MySQL untuk REST API Velora Skin
$koneksi = new mysqli("localhost", "root", "", "velora");
if ($koneksi->connect_error) {
    die("Koneksi gagal: " . $koneksi->connect_error);
}
