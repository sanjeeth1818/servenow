<?php
/**
 * Submit Rating and Review
 * POST /api/ratings/submit.php
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendResponse(false, "Method not allowed", null, 405);
}

$data = json_decode(file_get_contents("php://input"));

if (!isset($data->service_request_id) || !isset($data->user_id) || 
    !isset($data->provider_id) || !isset($data->rating)) {
    sendResponse(false, "Required fields missing", null, 400);
}

if ($data->rating < 1 || $data->rating > 5) {
    sendResponse(false, "Rating must be between 1 and 5", null, 400);
}

$database = new Database();
$db = $database->getConnection();

try {
    // Check if already rated
    $checkQuery = "SELECT id FROM ratings WHERE service_request_id = :request_id";
    $checkStmt = $db->prepare($checkQuery);
    $checkStmt->bindParam(':request_id', $data->service_request_id);
    $checkStmt->execute();

    if ($checkStmt->rowCount() > 0) {
        sendResponse(false, "This service has already been rated", null, 409);
    }

    // Insert rating
    $query = "INSERT INTO ratings (service_request_id, user_id, provider_id, rating, review) 
              VALUES (:service_request_id, :user_id, :provider_id, :rating, :review)";
    
    $stmt = $db->prepare($query);
    $stmt->bindParam(':service_request_id', $data->service_request_id);
    $stmt->bindParam(':user_id', $data->user_id);
    $stmt->bindParam(':provider_id', $data->provider_id);
    $stmt->bindParam(':rating', $data->rating);
    $stmt->bindParam(':review', $data->review);

    if ($stmt->execute()) {
        // Update provider's average rating
        $updateQuery = "UPDATE service_providers sp
                       SET rating = (
                           SELECT ROUND(AVG(rating), 2) 
                           FROM ratings 
                           WHERE provider_id = sp.id
                       )
                       WHERE sp.id = :provider_id";
        
        $updateStmt = $db->prepare($updateQuery);
        $updateStmt->bindParam(':provider_id', $data->provider_id);
        $updateStmt->execute();

        // Send notification to provider
        $notifQuery = "INSERT INTO notifications 
                      (user_type, user_id, title, message, type, reference_id) 
                      VALUES 
                      ('provider', :provider_id, 'New Rating', 
                       CONCAT('You received a ', :rating, ' star rating'), 
                       'rating', :request_id)";
        
        $notifStmt = $db->prepare($notifQuery);
        $notifStmt->bindParam(':provider_id', $data->provider_id);
        $notifStmt->bindParam(':rating', $data->rating);
        $notifStmt->bindParam(':request_id', $data->service_request_id);
        $notifStmt->execute();

        sendResponse(true, "Rating submitted successfully", null, 201);
    } else {
        sendResponse(false, "Failed to submit rating", null, 500);
    }

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>

