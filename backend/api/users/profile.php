<?php
/**
 * User Profile Endpoints
 * GET /api/users/profile.php?id=1&type=user
 * PUT /api/users/profile.php
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

$database = new Database();
$db = $database->getConnection();

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    // Get profile
    if (!isset($_GET['id']) || !isset($_GET['type'])) {
        sendResponse(false, "User ID and type are required", null, 400);
    }

    $userId = $_GET['id'];
    $userType = $_GET['type'];

    try {
        $table = $userType === 'user' ? 'users' : 'service_providers';
        
        $query = "SELECT * FROM " . $table . " WHERE id = :id LIMIT 1";
        $stmt = $db->prepare($query);
        $stmt->bindParam(':id', $userId);
        $stmt->execute();

        if ($stmt->rowCount() > 0) {
            $user = $stmt->fetch(PDO::FETCH_ASSOC);
            unset($user['password']);

            sendResponse(true, "Profile retrieved successfully", $user);
        } else {
            sendResponse(false, "User not found", null, 404);
        }
    } catch (Exception $e) {
        sendResponse(false, "Error: " . $e->getMessage(), null, 500);
    }

} else if ($method === 'PUT') {
    // Update profile
    $data = json_decode(file_get_contents("php://input"));

    if (!isset($data->id) || !isset($data->user_type)) {
        sendResponse(false, "User ID and type are required", null, 400);
    }

    $userId = $data->id;
    $userType = $data->user_type;

    try {
        if ($userType === 'user') {
            $query = "UPDATE users SET 
                      name = :name, 
                      phone = :phone, 
                      address = :address, 
                      latitude = :latitude, 
                      longitude = :longitude 
                      WHERE id = :id";
            
            $stmt = $db->prepare($query);
            $stmt->bindParam(':name', $data->name);
            $stmt->bindParam(':phone', $data->phone);
            $stmt->bindParam(':address', $data->address);
            $stmt->bindParam(':latitude', $data->latitude);
            $stmt->bindParam(':longitude', $data->longitude);
            $stmt->bindParam(':id', $userId);

        } else if ($userType === 'provider') {
            $query = "UPDATE service_providers SET 
                      name = :name, 
                      phone = :phone, 
                      address = :address, 
                      latitude = :latitude, 
                      longitude = :longitude,
                      service_category = :service_category,
                      experience_years = :experience_years,
                      skills = :skills,
                      description = :description,
                      hourly_rate = :hourly_rate,
                      is_available = :is_available
                      WHERE id = :id";
            
            $stmt = $db->prepare($query);
            $stmt->bindParam(':name', $data->name);
            $stmt->bindParam(':phone', $data->phone);
            $stmt->bindParam(':address', $data->address);
            $stmt->bindParam(':latitude', $data->latitude);
            $stmt->bindParam(':longitude', $data->longitude);
            $stmt->bindParam(':service_category', $data->service_category);
            $stmt->bindParam(':experience_years', $data->experience_years);
            $stmt->bindParam(':skills', $data->skills);
            $stmt->bindParam(':description', $data->description);
            $stmt->bindParam(':hourly_rate', $data->hourly_rate);
            $stmt->bindParam(':is_available', $data->is_available);
            $stmt->bindParam(':id', $userId);
        }

        if ($stmt->execute()) {
            // Get updated user data
            $getQuery = "SELECT * FROM " . $table . " WHERE id = :id LIMIT 1";
            $getStmt = $db->prepare($getQuery);
            $getStmt->bindParam(':id', $userId);
            $getStmt->execute();
            $updatedUser = $getStmt->fetch(PDO::FETCH_ASSOC);
            unset($updatedUser['password']);
            
            sendResponse(true, "Profile updated successfully", $updatedUser);
        } else {
            sendResponse(false, "Failed to update profile", null, 500);
        }

    } catch (Exception $e) {
        sendResponse(false, "Error: " . $e->getMessage(), null, 500);
    }
}
?>

