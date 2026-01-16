<?php
/**
 * Search Service Providers
 * GET /api/providers/search.php?category=Mechanic&lat=40.7128&lng=-74.0060&radius=50
 */

include_once '../config/cors.php';
include_once '../config/database.php';
include_once '../utils/helpers.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    sendResponse(false, "Method not allowed", null, 405);
}

$database = new Database();
$db = $database->getConnection();

try {
    // By default, only show verified and active providers (customers shouldn't see unverified providers)
    $query = "SELECT * FROM service_providers WHERE is_active = 1 AND is_verified = 1";
    $params = [];

    // Filter by category
    if (isset($_GET['category']) && !empty($_GET['category'])) {
        $query .= " AND service_category = :category";
        $params[':category'] = $_GET['category'];
    }

    // Filter by search query
    if (isset($_GET['search']) && !empty($_GET['search'])) {
        $query .= " AND (name LIKE :search OR skills LIKE :search OR description LIKE :search)";
        $params[':search'] = '%' . $_GET['search'] . '%';
    }

    // Filter by availability
    if (isset($_GET['available']) && $_GET['available'] === 'true') {
        $query .= " AND is_available = 1";
    }

    // Allow admin to see unverified providers if explicitly requested
    if (isset($_GET['include_unverified']) && $_GET['include_unverified'] === 'true') {
        // Remove the is_verified filter to show all providers
        $query = str_replace('AND is_verified = 1', '', $query);
    }

    // Calculate distance if lat/lng provided
    if (isset($_GET['lat']) && isset($_GET['lng'])) {
        $userLat = floatval($_GET['lat']);
        $userLng = floatval($_GET['lng']);
        $radius = isset($_GET['radius']) ? floatval($_GET['radius']) : 50; // Default 50km

        // Haversine formula for distance calculation
        // By default, only show verified providers
        $verifiedFilter = " AND is_verified = 1";
        if (isset($_GET['include_unverified']) && $_GET['include_unverified'] === 'true') {
            $verifiedFilter = "";
        }
        
        $query = "SELECT *, 
                  (6371 * acos(cos(radians($userLat)) 
                  * cos(radians(latitude)) 
                  * cos(radians(longitude) - radians($userLng)) 
                  + sin(radians($userLat)) 
                  * sin(radians(latitude)))) AS distance 
                  FROM service_providers 
                  WHERE is_active = 1 
                  $verifiedFilter
                  AND latitude IS NOT NULL 
                  AND longitude IS NOT NULL";

        // Re-add filters
        if (isset($_GET['category']) && !empty($_GET['category'])) {
            $query .= " AND service_category = :category";
        }
        if (isset($_GET['search']) && !empty($_GET['search'])) {
            $query .= " AND (name LIKE :search OR skills LIKE :search OR description LIKE :search)";
        }
        if (isset($_GET['available']) && $_GET['available'] === 'true') {
            $query .= " AND is_available = 1";
        }

        $query .= " HAVING distance <= $radius ORDER BY distance ASC";
    } else {
        $query .= " ORDER BY rating DESC, total_jobs DESC";
    }

    $stmt = $db->prepare($query);
    
    foreach ($params as $key => $value) {
        $stmt->bindValue($key, $value);
    }

    $stmt->execute();

    $providers = [];
    while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
        // Remove password from response
        unset($row['password']);
        $providers[] = $row;
    }

    sendResponse(true, "Providers retrieved successfully", $providers);

} catch (Exception $e) {
    sendResponse(false, "Error: " . $e->getMessage(), null, 500);
}
?>
