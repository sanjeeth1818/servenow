<?php
/**
 * Register Endpoint
 * POST /api/auth/register.php
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';
include_once '../utils/email_service.php';

// Get posted data
$data = json_decode(file_get_contents("php://input"));

if (!isset($data->name) || !isset($data->email) || !isset($data->password) || !isset($data->user_type)) {
    sendResponse(false, "Name, email, password, and user_type are required", null, 400);
}

$name = $data->name;
$email = $data->email;
$password = $data->password;
$userType = $data->user_type; // 'user' or 'provider'
$phone = isset($data->phone) ? $data->phone : null;
$address = isset($data->address) ? $data->address : null;
$latitude = isset($data->latitude) ? $data->latitude : null;
$longitude = isset($data->longitude) ? $data->longitude : null;

// Validate email
if (!validateEmail($email)) {
    sendResponse(false, "Invalid email format", null, 400);
}

// Validate password length
if (strlen($password) < 6) {
    sendResponse(false, "Password must be at least 6 characters", null, 400);
}

// Database connection
$database = new Database();
$db = $database->getConnection();

try {
    // Check if email already exists
    if ($userType === 'user') {
        $checkQuery = "SELECT id FROM users WHERE email = :email 
                      UNION 
                      SELECT id FROM service_providers WHERE email = :email 
                      UNION 
                      SELECT id FROM admins WHERE email = :email";
    } else {
        $checkQuery = "SELECT id FROM service_providers WHERE email = :email 
                      UNION 
                      SELECT id FROM users WHERE email = :email 
                      UNION 
                      SELECT id FROM admins WHERE email = :email";
    }
    
    $stmt = $db->prepare($checkQuery);
    $stmt->bindParam(':email', $email);
    $stmt->execute();

    if ($stmt->rowCount() > 0) {
        sendResponse(false, "Email already registered", null, 409);
    }

    // Hash password
    $hashedPassword = hashPassword($password);

    // Insert based on user type
    if ($userType === 'user') {
        $query = "INSERT INTO users (name, email, password, phone, address, latitude, longitude) 
                  VALUES (:name, :email, :password, :phone, :address, :latitude, :longitude)";
        
        $stmt = $db->prepare($query);
        $stmt->bindParam(':name', $name);
        $stmt->bindParam(':email', $email);
        $stmt->bindParam(':password', $hashedPassword);
        $stmt->bindParam(':phone', $phone);
        $stmt->bindParam(':address', $address);
        $stmt->bindParam(':latitude', $latitude);
        $stmt->bindParam(':longitude', $longitude);
        
    } else if ($userType === 'provider') {
        $serviceCategory = isset($data->service_category) ? $data->service_category : null;
        $experienceYears = isset($data->experience_years) ? $data->experience_years : 0;
        $skills = isset($data->skills) ? $data->skills : null;
        $description = isset($data->description) ? $data->description : null;
        $hourlyRate = isset($data->hourly_rate) ? $data->hourly_rate : 0;

        // For basic registration, allow empty service category (can be updated later)
        if (!$serviceCategory) {
            $serviceCategory = 'General'; // Default category
        }

        $query = "INSERT INTO service_providers 
                  (name, email, password, phone, address, latitude, longitude, service_category, 
                   experience_years, skills, description, hourly_rate) 
                  VALUES 
                  (:name, :email, :password, :phone, :address, :latitude, :longitude, :service_category, 
                   :experience_years, :skills, :description, :hourly_rate)";
        
        $stmt = $db->prepare($query);
        $stmt->bindParam(':name', $name);
        $stmt->bindParam(':email', $email);
        $stmt->bindParam(':password', $hashedPassword);
        $stmt->bindParam(':phone', $phone);
        $stmt->bindParam(':address', $address);
        $stmt->bindParam(':latitude', $latitude);
        $stmt->bindParam(':longitude', $longitude);
        $stmt->bindParam(':service_category', $serviceCategory);
        $stmt->bindParam(':experience_years', $experienceYears);
        $stmt->bindParam(':skills', $skills);
        $stmt->bindParam(':description', $description);
        $stmt->bindParam(':hourly_rate', $hourlyRate);
    } else {
        sendResponse(false, "Invalid user type", null, 400);
    }

    if ($stmt->execute()) {
        $userId = $db->lastInsertId();
        
        // Store password temporarily for email sending
        // For providers, we'll store it to send after approval
        if ($userType === 'provider') {
            // Store password temporarily (using simple encoding - in production use proper encryption)
            // This is only stored temporarily until approval email is sent
            $encodedPassword = base64_encode($password);
            try {
                $tempStmt = $db->prepare("INSERT INTO provider_password_temp (provider_id, temp_password, created_at) VALUES (?, ?, NOW()) ON DUPLICATE KEY UPDATE temp_password = VALUES(temp_password), created_at = NOW()");
                $tempStmt->execute([$userId, $encodedPassword]);
            } catch (Exception $e) {
                // If table doesn't exist, continue without storing (email will mention using registration password)
                error_log("Could not store temp password: " . $e->getMessage());
            }
        }
        
        // Send email notifications
        $emailService = new EmailService();
        
        if ($userType === 'user') {
            // Send welcome email with credentials to customer immediately
            $emailService->sendCustomerRegistrationEmail($email, $name, $password);
        } else if ($userType === 'provider') {
            // Send pending approval email to service provider
            $emailService->sendProviderRegistrationEmail($email, $name);
        }
        
        // Custom message for service providers who need admin approval
        $message = "Registration successful";
        if ($userType === 'provider') {
            $message = "Registration successful! Your account is pending admin approval. You will be able to login once an administrator verifies your account.";
        }
        
        sendResponse(true, $message, [
            'user_id' => $userId,
            'user_type' => $userType,
            'requires_verification' => $userType === 'provider'
        ], 201);
    } else {
        sendResponse(false, "Registration failed", null, 500);
    }

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>

