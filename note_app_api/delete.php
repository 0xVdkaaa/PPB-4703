<?php
// Praktikum 10: Web Service note_app - menghapus note
header('Access-Control-Allow-Origin: *');
header('Content-Type: application/json');
$connection = new mysqli("localhost", "root", "", "coba");
$id = $_POST['id'];
$result = mysqli_query($connection, "delete from note_app where id=" . $id);
if ($result) {
    echo json_encode([
        'message' => 'Data delete successfully'
    ]);
} else {
    echo json_encode([
        'message' => 'Data Failed to delete'
    ]);
}
