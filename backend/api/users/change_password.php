<?php
/**
 * Change User Password
 * POST /api/users/change_password.php
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

$database = new Database();
$db = $database->getConnection();

try {
    $data = json_decode(file_get_contents("php://input"));

    if (!isset($data->id) || !isset($data->user_type) || !isset($data->current_password) || !isset($data->new_password)) {
        sendResponse(false, "All fields are required", null, 400);
    }

    $userId = $data->id;
    $userType = $data->user_type;
    $currentPassword = $data->current_password;
    $newPassword = $data->new_password;

    // Validate new password length
    if (strlen($newPassword) < 6) {
        sendResponse(false, "New password must be at least 6 characters", null, 400);
    }

    $table = $userType === 'user' ? 'users' : 'service_providers';
    
    // Get current user
    $query = "SELECT * FROM " . $table . " WHERE id = :id LIMIT 1";
    $stmt = $db->prepare($query);
    $stmt->bindParam(':id', $userId);
    $stmt->execute();

    if ($stmt->rowCount() == 0) {
        sendResponse(false, "User not found", null, 404);
    }

    $user = $stmt->fetch(PDO::FETCH_ASSOC);

    // Verify current password
    if (!verifyPassword($currentPassword, $user['password'])) {
        sendResponse(false, "Current password is incorrect", null, 401);
    }

    // Hash new password
    $hashedPassword = hashPassword($newPassword);

    // Update password
    $updateQuery = "UPDATE " . $table . " SET password = :password WHERE id = :id";
    $updateStmt = $db->prepare($updateQuery);
    $updateStmt->bindParam(':password', $hashedPassword);
    $updateStmt->bindParam(':id', $userId);

    if ($updateStmt->execute()) {
        sendResponse(true, "Password changed successfully");
    } else {
        sendResponse(false, "Failed to change password", null, 500);
    }

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>

