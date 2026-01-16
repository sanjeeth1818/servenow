<?php
/**
 * Create Message
 * POST /api/messages/create.php
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

// Get posted data
$data = json_decode(file_get_contents("php://input"));

if (!isset($data->service_request_id) || !isset($data->sender_type) || !isset($data->sender_id) || !isset($data->message)) {
    sendResponse(false, "service_request_id, sender_type, sender_id, and message are required", null, 400);
}

$serviceRequestId = $data->service_request_id;
$senderType = $data->sender_type; // 'user' or 'provider'
$senderId = $data->sender_id;
$message = $data->message;

// Validate sender type
if (!in_array($senderType, ['user', 'provider'])) {
    sendResponse(false, "sender_type must be 'user' or 'provider'", null, 400);
}

$database = new Database();
$db = $database->getConnection();

try {
    // Verify service request exists
    $checkRequest = "SELECT * FROM service_requests WHERE id = :request_id";
    $stmt = $db->prepare($checkRequest);
    $stmt->bindParam(':request_id', $serviceRequestId);
    $stmt->execute();

    if ($stmt->rowCount() == 0) {
        sendResponse(false, "Service request not found", null, 404);
    }

    $request = $stmt->fetch(PDO::FETCH_ASSOC);

    // Verify sender is part of the request
    if ($senderType === 'user' && $request['user_id'] != $senderId) {
        sendResponse(false, "Unauthorized sender", null, 403);
    }
    if ($senderType === 'provider' && $request['provider_id'] != $senderId) {
        sendResponse(false, "Unauthorized sender", null, 403);
    }

    // Insert message
    $query = "INSERT INTO messages (service_request_id, sender_type, sender_id, message) 
              VALUES (:service_request_id, :sender_type, :sender_id, :message)";
    
    $stmt = $db->prepare($query);
    $stmt->bindParam(':service_request_id', $serviceRequestId);
    $stmt->bindParam(':sender_type', $senderType);
    $stmt->bindParam(':sender_id', $senderId);
    $stmt->bindParam(':message', $message);

    if ($stmt->execute()) {
        $messageId = $db->lastInsertId();

        // Create notification for receiver
        $receiverType = $senderType === 'user' ? 'provider' : 'user';
        $receiverId = $senderType === 'user' ? $request['provider_id'] : $request['user_id'];

        if ($receiverId) {
            $notifyQuery = "INSERT INTO notifications (user_type, user_id, title, message, type, reference_id)
                           VALUES (:user_type, :user_id, 'New Message', :message, 'message', :reference_id)";
            $stmt = $db->prepare($notifyQuery);
            $notifyMessage = substr($message, 0, 50) . (strlen($message) > 50 ? '...' : '');
            $stmt->bindParam(':user_type', $receiverType);
            $stmt->bindParam(':user_id', $receiverId);
            $stmt->bindParam(':message', $notifyMessage);
            $stmt->bindParam(':reference_id', $serviceRequestId);
            $stmt->execute();
        }

        // Get created message with sender details
        $getMessage = "SELECT m.*, 
                      CASE 
                        WHEN m.sender_type = 'user' THEN u.name 
                        WHEN m.sender_type = 'provider' THEN sp.name 
                      END as sender_name,
                      CASE 
                        WHEN m.sender_type = 'user' THEN u.profile_image 
                        WHEN m.sender_type = 'provider' THEN sp.profile_image 
                      END as sender_image
                      FROM messages m
                      LEFT JOIN users u ON m.sender_type = 'user' AND m.sender_id = u.id
                      LEFT JOIN service_providers sp ON m.sender_type = 'provider' AND m.sender_id = sp.id
                      WHERE m.id = :id";
        $stmt = $db->prepare($getMessage);
        $stmt->bindParam(':id', $messageId);
        $stmt->execute();
        $messageData = $stmt->fetch(PDO::FETCH_ASSOC);

        sendResponse(true, "Message sent successfully", $messageData, 201);
    } else {
        sendResponse(false, "Failed to send message", null, 500);
    }

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>

