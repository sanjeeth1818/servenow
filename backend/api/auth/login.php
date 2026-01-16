<?php
/**
 * Login Endpoint
 * POST /api/auth/login.php
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

// Get posted data
$data = json_decode(file_get_contents("php://input"));

if (!isset($data->email) || !isset($data->password) || !isset($data->user_type)) {
    sendResponse(false, "Email, password, and user_type are required", null, 400);
}

$email = $data->email;
$password = $data->password;
$userType = $data->user_type; // 'user', 'provider', or 'admin'

// Validate email
if (!validateEmail($email)) {
    sendResponse(false, "Invalid email format", null, 400);
}

// Database connection
$database = new Database();
$db = $database->getConnection();

try {
    // Determine table based on user type
    $table = '';
    switch ($userType) {
        case 'user':
            $table = 'users';
            break;
        case 'provider':
            $table = 'service_providers';
            break;
        case 'admin':
            $table = 'admins';
            break;
        default:
            sendResponse(false, "Invalid user type", null, 400);
    }

    // Query user - for providers, also check verification status
    if ($userType === 'provider') {
        $query = "SELECT * FROM " . $table . " WHERE email = :email AND is_active = 1 AND is_verified = 1 LIMIT 1";
    } else {
        $query = "SELECT * FROM " . $table . " WHERE email = :email AND is_active = 1 LIMIT 1";
    }
    
    $stmt = $db->prepare($query);
    $stmt->bindParam(':email', $email);
    $stmt->execute();

    if ($stmt->rowCount() > 0) {
        $user = $stmt->fetch(PDO::FETCH_ASSOC);

        // Verify password
        if (verifyPassword($password, $user['password'])) {
            // Remove password from response
            unset($user['password']);

            sendResponse(true, "Login successful", [
                'user' => $user,
                'user_type' => $userType,
                'token' => generateToken()
            ]);
        } else {
            sendResponse(false, "Invalid credentials", null, 401);
        }
    } else {
        // Check if provider exists but is not verified
        if ($userType === 'provider') {
            $checkQuery = "SELECT id FROM " . $table . " WHERE email = :email LIMIT 1";
            $checkStmt = $db->prepare($checkQuery);
            $checkStmt->bindParam(':email', $email);
            $checkStmt->execute();
            
            if ($checkStmt->rowCount() > 0) {
                sendResponse(false, "Your account is pending admin approval. Please wait for verification before logging in.", null, 403);
            } else {
                sendResponse(false, "User not found or inactive", null, 404);
            }
        } else {
            sendResponse(false, "User not found or inactive", null, 404);
        }
    }
} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>

