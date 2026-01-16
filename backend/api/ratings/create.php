<?php
/**
 * Create Rating/Review
 * POST /api/ratings/create.php
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

// Get posted data
$data = json_decode(file_get_contents("php://input"));

if (!isset($data->service_request_id) || !isset($data->user_id) || !isset($data->provider_id) || !isset($data->rating)) {
    sendResponse(false, "service_request_id, user_id, provider_id, and rating are required", null, 400);
}

$serviceRequestId = $data->service_request_id;
$userId = $data->user_id;
$providerId = $data->provider_id;
$rating = intval($data->rating);
$review = isset($data->review) ? $data->review : null;

// Validate rating
if ($rating < 1 || $rating > 5) {
    sendResponse(false, "Rating must be between 1 and 5", null, 400);
}

$database = new Database();
$db = $database->getConnection();

try {
    // Check if request exists and is completed
    $checkRequest = "SELECT * FROM service_requests 
                    WHERE id = :request_id 
                    AND user_id = :user_id 
                    AND provider_id = :provider_id 
                    AND status = 'completed'";
    $stmt = $db->prepare($checkRequest);
    $stmt->bindParam(':request_id', $serviceRequestId);
    $stmt->bindParam(':user_id', $userId);
    $stmt->bindParam(':provider_id', $providerId);
    $stmt->execute();

    if ($stmt->rowCount() == 0) {
        sendResponse(false, "Service request not found or not completed", null, 404);
    }

    // Check if rating already exists
    $checkRating = "SELECT id FROM ratings WHERE service_request_id = :request_id";
    $stmt = $db->prepare($checkRating);
    $stmt->bindParam(':request_id', $serviceRequestId);
    $stmt->execute();

    if ($stmt->rowCount() > 0) {
        sendResponse(false, "Rating already exists for this service request", null, 409);
    }

    // Insert rating
    $query = "INSERT INTO ratings (service_request_id, user_id, provider_id, rating, review) 
              VALUES (:service_request_id, :user_id, :provider_id, :rating, :review)";
    
    $stmt = $db->prepare($query);
    $stmt->bindParam(':service_request_id', $serviceRequestId);
    $stmt->bindParam(':user_id', $userId);
    $stmt->bindParam(':provider_id', $providerId);
    $stmt->bindParam(':rating', $rating);
    $stmt->bindParam(':review', $review);

    if ($stmt->execute()) {
        $ratingId = $db->lastInsertId();

        // Update provider's average rating
        $updateRating = "UPDATE service_providers sp
                        SET rating = (
                            SELECT AVG(rating) FROM ratings WHERE provider_id = sp.id
                        )
                        WHERE sp.id = :provider_id";
        $stmt = $db->prepare($updateRating);
        $stmt->bindParam(':provider_id', $providerId);
        $stmt->execute();

        // Create notification for provider
        $notifyQuery = "INSERT INTO notifications (user_type, user_id, title, message, type, reference_id)
                       VALUES ('provider', :provider_id, 'New Rating', 'You received a new rating', 'rating', :rating_id)";
        $stmt = $db->prepare($notifyQuery);
        $stmt->bindParam(':provider_id', $providerId);
        $stmt->bindParam(':rating_id', $ratingId);
        $stmt->execute();

        // Get created rating
        $getRating = "SELECT r.*, u.name as user_name, sp.name as provider_name
                     FROM ratings r
                     LEFT JOIN users u ON r.user_id = u.id
                     LEFT JOIN service_providers sp ON r.provider_id = sp.id
                     WHERE r.id = :id";
        $stmt = $db->prepare($getRating);
        $stmt->bindParam(':id', $ratingId);
        $stmt->execute();
        $ratingData = $stmt->fetch(PDO::FETCH_ASSOC);

        sendResponse(true, "Rating created successfully", $ratingData, 201);
    } else {
        sendResponse(false, "Failed to create rating", null, 500);
    }

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>

