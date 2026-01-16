<?php
/**
 * Create Service Request
 * POST /api/requests/create.php
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

// Get posted data
$data = json_decode(file_get_contents("php://input"));

if (!isset($data->user_id) || !isset($data->category) || !isset($data->title) || !isset($data->location_address)) {
    sendResponse(false, "user_id, category, title, and location_address are required", null, 400);
}

$userId = $data->user_id;
$category = $data->category;
$title = $data->title;
$description = isset($data->description) ? $data->description : null;
$locationAddress = $data->location_address;
$latitude = isset($data->latitude) ? $data->latitude : null;
$longitude = isset($data->longitude) ? $data->longitude : null;
$scheduledDate = isset($data->scheduled_date) ? $data->scheduled_date : null;
$estimatedPrice = isset($data->estimated_price) ? $data->estimated_price : null;

// Database connection
$database = new Database();
$db = $database->getConnection();

try {
    // Verify user exists
    $checkUser = "SELECT id FROM users WHERE id = :user_id AND is_active = 1";
    $stmt = $db->prepare($checkUser);
    $stmt->bindParam(':user_id', $userId);
    $stmt->execute();

    if ($stmt->rowCount() == 0) {
        sendResponse(false, "User not found or inactive", null, 404);
    }

    // Insert service request
    $query = "INSERT INTO service_requests 
              (user_id, category, title, description, location_address, latitude, longitude, 
               scheduled_date, estimated_price, status, payment_status) 
              VALUES 
              (:user_id, :category, :title, :description, :location_address, :latitude, :longitude, 
               :scheduled_date, :estimated_price, 'pending', 'pending')";
    
    $stmt = $db->prepare($query);
    $stmt->bindParam(':user_id', $userId);
    $stmt->bindParam(':category', $category);
    $stmt->bindParam(':title', $title);
    $stmt->bindParam(':description', $description);
    $stmt->bindParam(':location_address', $locationAddress);
    $stmt->bindParam(':latitude', $latitude);
    $stmt->bindParam(':longitude', $longitude);
    $stmt->bindParam(':scheduled_date', $scheduledDate);
    $stmt->bindParam(':estimated_price', $estimatedPrice);

    if ($stmt->execute()) {
        $requestId = $db->lastInsertId();

        // Create notification for available providers in the category
        $notifyQuery = "INSERT INTO notifications (user_type, user_id, title, message, type, reference_id)
                       SELECT 'provider', id, :title, :message, 'new_request', :reference_id
                       FROM service_providers 
                       WHERE service_category = :category 
                       AND is_active = 1 
                       AND is_available = 1";
        
        $notifyStmt = $db->prepare($notifyQuery);
        $notifyTitle = "New Service Request";
        $notifyMessage = "A new $category request is available: $title";
        $notifyStmt->bindParam(':title', $notifyTitle);
        $notifyStmt->bindParam(':message', $notifyMessage);
        $notifyStmt->bindParam(':reference_id', $requestId);
        $notifyStmt->bindParam(':category', $category);
        $notifyStmt->execute();

        // Get the created request
        $getRequest = "SELECT sr.*, u.name as user_name, u.phone as user_phone 
                      FROM service_requests sr
                      LEFT JOIN users u ON sr.user_id = u.id
                      WHERE sr.id = :id";
        $stmt = $db->prepare($getRequest);
        $stmt->bindParam(':id', $requestId);
        $stmt->execute();
        $request = $stmt->fetch(PDO::FETCH_ASSOC);

        sendResponse(true, "Service request created successfully", $request, 201);
    } else {
        sendResponse(false, "Failed to create service request", null, 500);
    }

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>
