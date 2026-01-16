<?php
/**
 * Update User Profile (with image upload support)
 * POST /api/users/update_profile.php
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

// Allow multipart/form-data for file uploads
$database = new Database();
$db = $database->getConnection();

try {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        sendResponse(false, "Method not allowed", null, 405);
    }

    // Get form data
    $userId = $_POST['id'] ?? null;
    $userType = $_POST['user_type'] ?? null;
    $name = $_POST['name'] ?? null;
    $phone = $_POST['phone'] ?? null;
    $address = $_POST['address'] ?? null;
    $latitude = isset($_POST['latitude']) && $_POST['latitude'] !== '' ? $_POST['latitude'] : null;
    $longitude = isset($_POST['longitude']) && $_POST['longitude'] !== '' ? $_POST['longitude'] : null;

    if (!$userId || !$userType) {
        sendResponse(false, "User ID and type are required", null, 400);
    }

    $table = $userType === 'user' ? 'users' : 'service_providers';
    
    // Get current user data
    $currentQuery = "SELECT * FROM " . $table . " WHERE id = :id LIMIT 1";
    $currentStmt = $db->prepare($currentQuery);
    $currentStmt->bindParam(':id', $userId);
    $currentStmt->execute();
    
    if ($currentStmt->rowCount() == 0) {
        sendResponse(false, "User not found", null, 404);
    }
    
    $currentUser = $currentStmt->fetch(PDO::FETCH_ASSOC);

    // Handle profile image upload
    $profileImage = $currentUser['profile_image']; // Keep existing if not uploaded
    if (isset($_FILES['profile_image']) && $_FILES['profile_image']['error'] === UPLOAD_ERR_OK) {
        $allowedTypes = ['image/jpeg', 'image/jpg', 'image/png', 'image/gif'];
        $fileType = $_FILES['profile_image']['type'];
        
        if (!in_array($fileType, $allowedTypes)) {
            sendResponse(false, "Invalid file type. Only JPEG, PNG, and GIF are allowed.", null, 400);
        }
        
        // Delete old image if exists
        if ($profileImage && file_exists('../uploads/' . $profileImage)) {
            deleteFile($profileImage, '../uploads/');
        }
        
        // Upload new image
        $uploadedFile = uploadFile($_FILES['profile_image'], '../uploads/');
        if ($uploadedFile) {
            $profileImage = $uploadedFile;
        } else {
            sendResponse(false, "Failed to upload image", null, 500);
        }
    }

    // Build update query
    $updates = [];
    $params = [':id' => $userId];

    if ($name !== null) {
        $updates[] = "name = :name";
        $params[':name'] = $name;
    }
    
    if ($phone !== null) {
        $updates[] = "phone = :phone";
        $params[':phone'] = $phone;
    }
    
    if ($address !== null) {
        $updates[] = "address = :address";
        $params[':address'] = $address;
    }
    
    if ($latitude !== null) {
        $updates[] = "latitude = :latitude";
        $params[':latitude'] = $latitude;
    }
    
    if ($longitude !== null) {
        $updates[] = "longitude = :longitude";
        $params[':longitude'] = $longitude;
    }
    
    // Only update profile_image if a new image was uploaded
    if (isset($_FILES['profile_image']) && $_FILES['profile_image']['error'] === UPLOAD_ERR_OK) {
        $updates[] = "profile_image = :profile_image";
        $params[':profile_image'] = $profileImage;
    }

    if (empty($updates)) {
        sendResponse(false, "No fields to update", null, 400);
    }

    // Always update the updated_at timestamp
    $updates[] = "updated_at = NOW()";

    $query = "UPDATE " . $table . " SET " . implode(", ", $updates) . " WHERE id = :id";
    $stmt = $db->prepare($query);
    
    foreach ($params as $key => $value) {
        $stmt->bindValue($key, $value);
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
?>

