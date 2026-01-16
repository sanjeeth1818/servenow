<?php
/**
 * Update Service Request
 * PUT /api/requests/update.php
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

// Get posted data
$data = json_decode(file_get_contents("php://input"));

if (!isset($data->id)) {
    sendResponse(false, "Request ID is required", null, 400);
}

$requestId = $data->id;
$providerId = isset($data->provider_id) ? $data->provider_id : null;
$status = isset($data->status) ? $data->status : null;
$estimatedPrice = isset($data->estimated_price) ? $data->estimated_price : null;
$finalPrice = isset($data->final_price) ? $data->final_price : null;
$paymentStatus = isset($data->payment_status) ? $data->payment_status : null;
$paymentMethod = isset($data->payment_method) ? $data->payment_method : null;

// Database connection
$database = new Database();
$db = $database->getConnection();

try {
    // Get current request
    $checkQuery = "SELECT * FROM service_requests WHERE id = :id";
    $stmt = $db->prepare($checkQuery);
    $stmt->bindParam(':id', $requestId);
    $stmt->execute();

    if ($stmt->rowCount() == 0) {
        sendResponse(false, "Service request not found", null, 404);
    }

    $currentRequest = $stmt->fetch(PDO::FETCH_ASSOC);

    // Build update query dynamically
    $updates = [];
    $params = [':id' => $requestId];

    if ($providerId !== null) {
        $updates[] = "provider_id = :provider_id";
        $params[':provider_id'] = $providerId;
    }

    if ($status !== null) {
        $updates[] = "status = :status";
        $params[':status'] = $status;

        // If status is completed, set completed_at
        if ($status === 'completed') {
            $updates[] = "completed_at = NOW()";
        }
    }

    if ($estimatedPrice !== null) {
        $updates[] = "estimated_price = :estimated_price";
        $params[':estimated_price'] = $estimatedPrice;
    }

    if ($finalPrice !== null) {
        $updates[] = "final_price = :final_price";
        $params[':final_price'] = $finalPrice;
    }

    if ($paymentStatus !== null) {
        $updates[] = "payment_status = :payment_status";
        $params[':payment_status'] = $paymentStatus;
    }

    if ($paymentMethod !== null) {
        $updates[] = "payment_method = :payment_method";
        $params[':payment_method'] = $paymentMethod;
    }

    if (empty($updates)) {
        sendResponse(false, "No fields to update", null, 400);
    }

    $query = "UPDATE service_requests SET " . implode(", ", $updates) . " WHERE id = :id";
    $stmt = $db->prepare($query);
    
    foreach ($params as $key => $value) {
        $stmt->bindValue($key, $value);
    }

    if ($stmt->execute()) {
        // Create notifications based on status change
        if ($status !== null && $status !== $currentRequest['status']) {
            $notifyUserId = null;
            $notifyUserType = null;
            $notifyTitle = "";
            $notifyMessage = "";

            switch ($status) {
                case 'accepted':
                    $notifyUserId = $currentRequest['user_id'];
                    $notifyUserType = 'user';
                    $notifyTitle = "Request Accepted";
                    $notifyMessage = "Your service request has been accepted by a provider";
                    break;
                case 'rejected':
                    $notifyUserId = $currentRequest['user_id'];
                    $notifyUserType = 'user';
                    $notifyTitle = "Request Rejected";
                    $notifyMessage = "Your service request was rejected";
                    break;
                case 'in_progress':
                    $notifyUserId = $currentRequest['user_id'];
                    $notifyUserType = 'user';
                    $notifyTitle = "Service Started";
                    $notifyMessage = "Your service is now in progress";
                    break;
                case 'completed':
                    $notifyUserId = $currentRequest['user_id'];
                    $notifyUserType = 'user';
                    $notifyTitle = "Service Completed";
                    $notifyMessage = "Your service has been completed. Please rate your experience";
                    break;
                case 'cancelled':
                    if ($currentRequest['provider_id']) {
                        $notifyUserId = $currentRequest['provider_id'];
                        $notifyUserType = 'provider';
                        $notifyTitle = "Request Cancelled";
                        $notifyMessage = "A service request has been cancelled";
                    }
                    break;
            }

            if ($notifyUserId && $notifyUserType) {
                $notifyQuery = "INSERT INTO notifications (user_type, user_id, title, message, type, reference_id)
                               VALUES (:user_type, :user_id, :title, :message, 'request_update', :reference_id)";
                $notifyStmt = $db->prepare($notifyQuery);
                $notifyStmt->bindParam(':user_type', $notifyUserType);
                $notifyStmt->bindParam(':user_id', $notifyUserId);
                $notifyStmt->bindParam(':title', $notifyTitle);
                $notifyStmt->bindParam(':message', $notifyMessage);
                $notifyStmt->bindParam(':reference_id', $requestId);
                $notifyStmt->execute();
            }
        }

        // Update provider stats if status changed to completed
        // Only increment if status is changing TO completed FROM a non-completed status
        if ($status === 'completed' && $currentRequest['status'] !== 'completed') {
            // Use provider_id from current request, or from update if provided
            $providerIdToUpdate = $currentRequest['provider_id'] ?? $providerId;
            
            if ($providerIdToUpdate) {
                // Increment total_jobs for the provider
                $updateProvider = "UPDATE service_providers SET total_jobs = total_jobs + 1 WHERE id = :provider_id";
                $stmt = $db->prepare($updateProvider);
                $stmt->bindParam(':provider_id', $providerIdToUpdate);
                $stmt->execute();
            }
        }
        
        // Handle case where status changes FROM completed to something else (decrement)
        // This prevents double-counting if a request is marked completed again
        if ($status !== null && $status !== 'completed' && $currentRequest['status'] === 'completed' && $currentRequest['provider_id']) {
            $decrementProvider = "UPDATE service_providers SET total_jobs = GREATEST(0, total_jobs - 1) WHERE id = :provider_id";
            $stmt = $db->prepare($decrementProvider);
            $stmt->bindParam(':provider_id', $currentRequest['provider_id']);
            $stmt->execute();
        }

        // Get updated request
        $getRequest = "SELECT sr.*, u.name as user_name, u.phone as user_phone,
                      sp.name as provider_name, sp.phone as provider_phone, sp.rating as provider_rating
                      FROM service_requests sr
                      LEFT JOIN users u ON sr.user_id = u.id
                      LEFT JOIN service_providers sp ON sr.provider_id = sp.id
                      WHERE sr.id = :id";
        $stmt = $db->prepare($getRequest);
        $stmt->bindParam(':id', $requestId);
        $stmt->execute();
        $request = $stmt->fetch(PDO::FETCH_ASSOC);

        sendResponse(true, "Service request updated successfully", $request);
    } else {
        sendResponse(false, "Failed to update service request", null, 500);
    }

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>
