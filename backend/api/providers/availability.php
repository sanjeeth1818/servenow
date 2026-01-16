<?php
/**
 * Update Provider Availability
 * PUT /api/providers/availability.php
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

// Get posted data
$data = json_decode(file_get_contents("php://input"));

if (!isset($data->provider_id) || !isset($data->is_available)) {
    sendResponse(false, "provider_id and is_available are required", null, 400);
}

$providerId = $data->provider_id;
$isAvailable = $data->is_available ? 1 : 0;

// Database connection
$database = new Database();
$db = $database->getConnection();

try {
    $query = "UPDATE service_providers SET is_available = :is_available WHERE id = :id";
    $stmt = $db->prepare($query);
    $stmt->bindParam(':is_available', $isAvailable);
    $stmt->bindParam(':id', $providerId);

    if ($stmt->execute()) {
        sendResponse(true, "Availability updated successfully", [
            'provider_id' => $providerId,
            'is_available' => $isAvailable == 1
        ]);
    } else {
        sendResponse(false, "Failed to update availability", null, 500);
    }

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>

