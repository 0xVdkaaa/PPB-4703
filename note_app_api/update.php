<?php
// Praktikum 10: Web Service note_app - mengubah note
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
$connection = new mysqli("localhost", "root", "", "coba");
$title = $_POST['title'];
$content = $_POST['content'];
$id = $_POST['id'];
$result = mysqli_query($connection, "update note_app set title='$title', content='$content' where id='$id'");
if ($result) {
    echo json_encode([
        'message' => 'Data edit successfully'
    ]);
} else {
    echo json_encode([
        'message' => 'Data Failed to update'
    ]);
}
