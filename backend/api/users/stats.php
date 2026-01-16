<?php
/**
 * Get User Statistics
 * GET /api/users/stats.php?user_id=1&user_type=user
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

$database = new Database();
$db = $database->getConnection();

try {
    if (!isset($_GET['user_id']) || !isset($_GET['user_type'])) {
        sendResponse(false, "User ID and type are required", null, 400);
    }

    $userId = $_GET['user_id'];
    $userType = $_GET['user_type'];

    if ($userType === 'user') {
        // Customer statistics
        $stats = [
            'total_requests' => 0,
            'pending_requests' => 0,
            'completed_requests' => 0,
            'cancelled_requests' => 0,
            'total_spent' => 0,
        ];

        // Get request counts
        $countQuery = "SELECT 
                       COUNT(*) as total,
                       SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) as pending,
                       SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) as completed,
                       SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) as cancelled,
                       COALESCE(SUM(CASE WHEN status = 'completed' THEN final_price ELSE 0 END), 0) as total_spent
                       FROM service_requests 
                       WHERE user_id = :user_id";
        $stmt = $db->prepare($countQuery);
        $stmt->bindParam(':user_id', $userId);
        $stmt->execute();
        $result = $stmt->fetch(PDO::FETCH_ASSOC);
        
        $stats['total_requests'] = (int)$result['total'];
        $stats['pending_requests'] = (int)$result['pending'];
        $stats['completed_requests'] = (int)$result['completed'];
        $stats['cancelled_requests'] = (int)$result['cancelled'];
        $stats['total_spent'] = (float)$result['total_spent'];

        sendResponse(true, "Statistics retrieved successfully", $stats);
    } else {
        sendResponse(false, "Invalid user type", null, 400);
    }

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>

