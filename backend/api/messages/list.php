<?php
/**
 * List Messages for a Service Request
 * GET /api/messages/list.php?service_request_id=1
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    sendResponse(false, "Method not allowed", null, 405);
}

if (!isset($_GET['service_request_id'])) {
    sendResponse(false, "service_request_id is required", null, 400);
}

$serviceRequestId = $_GET['service_request_id'];

$database = new Database();
$db = $database->getConnection();

try {
    $query = "SELECT m.*, 
              CASE 
                WHEN m.sender_type = 'user' THEN u.name 
                WHEN m.sender_type = 'provider' THEN sp.name 
              END as sender_name,
              CASE 
                WHEN m.sender_type = 'user' THEN u.profile_image 
                WHEN m.sender_type = 'provider' THEN sp.profile_image 
              END as sender_image
              FROM messages m
              LEFT JOIN users u ON m.sender_type = 'user' AND m.sender_id = u.id
              LEFT JOIN service_providers sp ON m.sender_type = 'provider' AND m.sender_id = sp.id
              WHERE m.service_request_id = :service_request_id
              ORDER BY m.created_at ASC";

    $stmt = $db->prepare($query);
    $stmt->bindParam(':service_request_id', $serviceRequestId);
    $stmt->execute();

    $messages = [];
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $messages[] = $row;
    }

    sendResponse(true, "Messages retrieved successfully", $messages);

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>
