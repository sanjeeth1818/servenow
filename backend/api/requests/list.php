<?php
/**
 * List Service Requests
 * GET /api/requests/list.php?user_id=1&user_type=user
 * GET /api/requests/list.php?provider_id=1&status=pending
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
    $query = "SELECT sr.*, u.name as user_name, u.phone as user_phone, 
              sp.name as provider_name, sp.phone as provider_phone, sp.rating as provider_rating
              FROM service_requests sr
              LEFT JOIN users u ON sr.user_id = u.id
              LEFT JOIN service_providers sp ON sr.provider_id = sp.id
              WHERE 1=1";
    
    $params = [];

    if (isset($_GET['user_id'])) {
        $query .= " AND sr.user_id = :user_id";
        $params[':user_id'] = $_GET['user_id'];
    }

    if (isset($_GET['provider_id'])) {
        $query .= " AND sr.provider_id = :provider_id";
        $params[':provider_id'] = $_GET['provider_id'];
    }

    if (isset($_GET['status'])) {
        $statusValue = $_GET['status'];
        if (strpos($statusValue, ',') !== false) {
            // Handle comma-separated status values
            $statuses = explode(',', $statusValue);
            $placeholders = [];
            foreach ($statuses as $index => $status) {
                $paramKey = ":status_$index";
                $placeholders[] = $paramKey;
                $params[$paramKey] = trim($status);
            }
            $query .= " AND sr.status IN (" . implode(',', $placeholders) . ")";
        } else {
            // Handle single status value
            $query .= " AND sr.status = :status";
            $params[':status'] = $statusValue;
        }
    }

    if (isset($_GET['category'])) {
        $query .= " AND sr.category = :category";
        $params[':category'] = $_GET['category'];
    }

    // For providers to see available requests
    if (isset($_GET['available']) && $_GET['available'] === 'true' && isset($_GET['category'])) {
        $query .= " AND sr.status = 'pending' AND sr.provider_id IS NULL";
    }

    $query .= " ORDER BY sr.created_at DESC";

    $stmt = $db->prepare($query);
    
    foreach ($params as $key => $value) {
        $stmt->bindValue($key, $value);
    }

    $stmt->execute();

    $requests = [];
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $requests[] = $row;
    }

    sendResponse(true, "Requests retrieved successfully", $requests);

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>

