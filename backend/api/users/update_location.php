<?php
/**
 * Update User Location
 * PUT /api/users/update_location.php
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

// Get posted data
$data = json_decode(file_get_contents("php://input"));

if (!isset($data->user_id)) {
    sendResponse(false, "user_id is required", null, 400);
}

$userId = $data->user_id;
$latitude = isset($data->latitude) ? $data->latitude : null;
$longitude = isset($data->longitude) ? $data->longitude : null;
$address = isset($data->address) ? $data->address : null;

// Database connection
$database = new Database();
$db = $database->getConnection();

try {
    // Check if user exists
    $checkQuery = "SELECT * FROM users WHERE id = :id";
    $stmt = $db->prepare($checkQuery);
    $stmt->bindParam(':id', $userId);
    $stmt->execute();

    if ($stmt->rowCount() == 0) {
        sendResponse(false, "User not found", null, 404);
    }

    // Build update query dynamically
    $updates = [];
    $params = [':id' => $userId];

    if ($latitude !== null) {
        $updates[] = "latitude = :latitude";
        $params[':latitude'] = $latitude;
    }

    if ($longitude !== null) {
        $updates[] = "longitude = :longitude";
        $params[':longitude'] = $longitude;
    }

    if ($address !== null) {
        $updates[] = "address = :address";
        $params[':address'] = $address;
    }

    if (empty($updates)) {
        sendResponse(false, "No location data to update", null, 400);
    }

    $query = "UPDATE users SET " . implode(", ", $updates) . " WHERE id = :id";
    $stmt = $db->prepare($query);
    
    foreach ($params as $key => $value) {
        $stmt->bindValue($key, $value);
    }

    if ($stmt->execute()) {
        // Get updated user
        $getUser = "SELECT * FROM users WHERE id = :id";
        $stmt = $db->prepare($getUser);
        $stmt->bindParam(':id', $userId);
        $stmt->execute();
        $user = $stmt->fetch(PDO::FETCH_ASSOC);

        sendResponse(true, "Location updated successfully", $user);
    } else {
        sendResponse(false, "Failed to update location", null, 500);
    }

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>

