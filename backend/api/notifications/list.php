<?php
/**
 * List Notifications
 * GET /api/notifications/list.php?user_type=user&user_id=1
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    sendResponse(false, "Method not allowed", null, 405);
}

if (!isset($_GET['user_type']) || !isset($_GET['user_id'])) {
    sendResponse(false, "user_type and user_id are required", null, 400);
}

$userType = $_GET['user_type'];
$userId = $_GET['user_id'];
$unreadOnly = isset($_GET['unread_only']) && $_GET['unread_only'] === 'true';

$database = new Database();
$db = $database->getConnection();

try {
    $query = "SELECT * FROM notifications 
              WHERE user_type = :user_type AND user_id = :user_id";
    
    if ($unreadOnly) {
        $query .= " AND is_read = 0";
    }
    
    $query .= " ORDER BY created_at DESC";

    $stmt = $db->prepare($query);
    $stmt->bindParam(':user_type', $userType);
    $stmt->bindParam(':user_id', $userId);
    $stmt->execute();

    $notifications = [];
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $notifications[] = $row;
    }

    sendResponse(true, "Notifications retrieved successfully", $notifications);

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>
