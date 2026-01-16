<?php
/**
 * List Ratings
 * GET /api/ratings/list.php?provider_id=1
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    sendResponse(false, "Method not allowed", null, 405);
}

$database = new Database();
$db = $database->getConnection();

try {
    $query = "SELECT r.*, u.name as user_name, u.profile_image as user_image, 
              sr.title as service_title
              FROM ratings r
              LEFT JOIN users u ON r.user_id = u.id
              LEFT JOIN service_requests sr ON r.service_request_id = sr.id
              WHERE 1=1";
    
    $params = [];

    if (isset($_GET['provider_id'])) {
        $query .= " AND r.provider_id = :provider_id";
        $params[':provider_id'] = $_GET['provider_id'];
    }

    if (isset($_GET['user_id'])) {
        $query .= " AND r.user_id = :user_id";
        $params[':user_id'] = $_GET['user_id'];
    }

    $query .= " ORDER BY r.created_at DESC";

    $stmt = $db->prepare($query);
    
    foreach ($params as $key => $value) {
        $stmt->bindValue($key, $value);
    }

    $stmt->execute();

    $ratings = [];
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $ratings[] = $row;
    }

    sendResponse(true, "Ratings retrieved successfully", $ratings);

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>

