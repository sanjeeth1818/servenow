<?php
/**
 * Update Provider Profile
 * PUT /api/providers/update.php
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

// Get posted data
$data = json_decode(file_get_contents("php://input"));

if (!isset($data->provider_id)) {
    sendResponse(false, "provider_id is required", null, 400);
}

$providerId = $data->provider_id;

// Database connection
$database = new Database();
$db = $database->getConnection();

try {
    // Check if provider exists
    $checkQuery = "SELECT * FROM service_providers WHERE id = :id";
    $stmt = $db->prepare($checkQuery);
    $stmt->bindParam(':id', $providerId);
    $stmt->execute();

    if ($stmt->rowCount() == 0) {
        sendResponse(false, "Provider not found", null, 404);
    }

    // Build update query dynamically
    $updates = [];
    $params = [':id' => $providerId];

    if (isset($data->is_available)) {
        $updates[] = "is_available = :is_available";
        $params[':is_available'] = $data->is_available ? 1 : 0;
    }

    if (isset($data->name)) {
        $updates[] = "name = :name";
        $params[':name'] = $data->name;
    }

    if (isset($data->phone)) {
        $updates[] = "phone = :phone";
        $params[':phone'] = $data->phone;
    }

    if (isset($data->address)) {
        $updates[] = "address = :address";
        $params[':address'] = $data->address;
    }

    if (isset($data->latitude)) {
        $updates[] = "latitude = :latitude";
        $params[':latitude'] = $data->latitude;
    }

    if (isset($data->longitude)) {
        $updates[] = "longitude = :longitude";
        $params[':longitude'] = $data->longitude;
    }

    if (isset($data->service_category)) {
        $updates[] = "service_category = :service_category";
        $params[':service_category'] = $data->service_category;
    }

    if (isset($data->experience_years)) {
        $updates[] = "experience_years = :experience_years";
        $params[':experience_years'] = $data->experience_years;
    }

    if (isset($data->skills)) {
        $updates[] = "skills = :skills";
        $params[':skills'] = $data->skills;
    }

    if (isset($data->description)) {
        $updates[] = "description = :description";
        $params[':description'] = $data->description;
    }

    if (isset($data->hourly_rate)) {
        $updates[] = "hourly_rate = :hourly_rate";
        $params[':hourly_rate'] = $data->hourly_rate;
    }

    if (empty($updates)) {
        sendResponse(false, "No fields to update", null, 400);
    }

    $query = "UPDATE service_providers SET " . implode(", ", $updates) . " WHERE id = :id";
    $stmt = $db->prepare($query);
    
    foreach ($params as $key => $value) {
        $stmt->bindValue($key, $value);
    }

    if ($stmt->execute()) {
        // Get updated provider
        $getProvider = "SELECT * FROM service_providers WHERE id = :id";
        $stmt = $db->prepare($getProvider);
        $stmt->bindParam(':id', $providerId);
        $stmt->execute();
        $provider = $stmt->fetch(PDO::FETCH_ASSOC);
        
        // Remove password from response
        unset($provider['password']);

        sendResponse(true, "Provider updated successfully", $provider);
    } else {
        sendResponse(false, "Failed to update provider", null, 500);
    }

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>

