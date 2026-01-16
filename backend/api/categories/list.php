<?php
/**
 * List Service Categories
 * GET /api/categories/list.php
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
    $query = "SELECT * FROM service_categories WHERE is_active = 1 ORDER BY name ASC";
    $stmt = $db->prepare($query);
    $stmt->execute();

    $categories = [];
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        $categories[] = $row;
    }

    sendResponse(true, "Categories retrieved successfully", $categories);

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>

