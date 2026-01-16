<?php
/**
 * Send Message
 * POST /api/messages/send.php
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    sendResponse(false, "Method not allowed", null, 405);
}

$data = json_decode(file_get_contents("php://input"));

if (!isset($data->service_request_id) || !isset($data->sender_type) || 
    !isset($data->sender_id) || !isset($data->message)) {
    sendResponse(false, "Required fields missing", null, 400);
}

$database = new Database();
$db = $database->getConnection();

try {
    $query = "INSERT INTO messages (service_request_id, sender_type, sender_id, message) 
              VALUES (:service_request_id, :sender_type, :sender_id, :message)";
    
    $stmt = $db->prepare($query);
    $stmt->bindParam(':service_request_id', $data->service_request_id);
    $stmt->bindParam(':sender_type', $data->sender_type);
    $stmt->bindParam(':sender_id', $data->sender_id);
    $stmt->bindParam(':message', $data->message);

    if ($stmt->execute()) {
        $messageId = $db->lastInsertId();
        
        // Get request details for notification
        $requestQuery = "SELECT user_id, provider_id FROM service_requests WHERE id = :id";
        $requestStmt = $db->prepare($requestQuery);
        $requestStmt->bindParam(':id', $data->service_request_id);
        $requestStmt->execute();
        $request = $requestStmt->fetch(PDO::FETCH_ASSOC);

        // Send notification to recipient
        $recipientType = $data->sender_type === 'user' ? 'provider' : 'user';
        $recipientId = $data->sender_type === 'user' ? $request['provider_id'] : $request['user_id'];

        if ($recipientId) {
            $notifQuery = "INSERT INTO notifications 
                          (user_type, user_id, title, message, type, reference_id) 
                          VALUES 
                          (:user_type, :user_id, 'New Message', :message, 'message', :reference_id)";
            
            $notifStmt = $db->prepare($notifQuery);
            $notifStmt->bindParam(':user_type', $recipientType);
            $notifStmt->bindParam(':user_id', $recipientId);
            $truncatedMessage = substr($data->message, 0, 50) . (strlen($data->message) > 50 ? '...' : '');
            $notifStmt->bindParam(':message', $truncatedMessage);
            $notifStmt->bindParam(':reference_id', $data->service_request_id);
            $notifStmt->execute();
        }

        sendResponse(true, "Message sent successfully", ['message_id' => $messageId], 201);
    } else {
        sendResponse(false, "Failed to send message", null, 500);
    }

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>

