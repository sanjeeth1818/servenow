<?php
/**
 * Mark Notification as Read
 * PUT /api/notifications/mark_read.php
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

// Get posted data
$data = json_decode(file_get_contents("php://input"));

if (!isset($data->id)) {
    sendResponse(false, "Notification ID is required", null, 400);
}

$notificationId = $data->id;

$database = new Database();
$db = $database->getConnection();

try {
    $query = "UPDATE notifications SET is_read = 1 WHERE id = :id";
    $stmt = $db->prepare($query);
    $stmt->bindParam(':id', $notificationId);

    if ($stmt->execute()) {
        sendResponse(true, "Notification marked as read");
    } else {
        sendResponse(false, "Failed to update notification", null, 500);
    }

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>

