<?php
/**
 * Get Service Request Details
 * GET /api/requests/details.php?request_id=1
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    sendResponse(false, "Method not allowed", null, 405);
}

if (!isset($_GET['request_id'])) {
    sendResponse(false, "request_id is required", null, 400);
}

$requestId = $_GET['request_id'];

$database = new Database();
$db = $database->getConnection();

try {
    $query = "SELECT sr.*, 
              u.name as user_name, u.phone as user_phone, u.email as user_email,
              sp.name as provider_name, sp.phone as provider_phone, sp.rating as provider_rating
              FROM service_requests sr
              LEFT JOIN users u ON sr.user_id = u.id
              LEFT JOIN service_providers sp ON sr.provider_id = sp.id
              WHERE sr.id = :request_id";

    $stmt = $db->prepare($query);
    $stmt->bindParam(':request_id', $requestId);
    $stmt->execute();

    if ($stmt->rowCount() > 0) {
        $request = $stmt->fetch(PDO::FETCH_ASSOC);
        sendResponse(true, "Request retrieved successfully", $request);
    } else {
        sendResponse(false, "Request not found", null, 404);
    }

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>

