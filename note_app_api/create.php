<?php
// Praktikum 10: Web Service note_app - menambah note baru
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
$connection = new mysqli("localhost", "root", "", "coba");
$title = $_POST['title'];
$content = $_POST['content'];
$date = date('Y-m-d');
$result = mysqli_query($connection, "insert into note_app set title='$title', content='$content', date='$date'");
if ($result) {
    echo json_encode([
        'message' => 'Data input successfully'
    ]);
} else {
    echo json_encode([
        'message' => 'Data Failed to input'
    ]);
}
