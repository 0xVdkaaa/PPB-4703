<?php
// Praktikum 10: Web Service note_app - membaca semua note
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
$connection = new mysqli("localhost", "root", "", "coba");
$data = mysqli_query($connection, "select * from note_app");
$data = mysqli_fetch_all($data, MYSQLI_ASSOC);
echo json_encode($data);
