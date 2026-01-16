<?php
/**
 * Database Connection Test Script
 * Access via: http://localhost/servenow/backend/test_connection.php
 */

header('Content-Type: application/json');

$results = [
    'tests' => [],
    'overall_status' => 'success'
];

// Test 1: Database Connection
try {
    $conn = new PDO(
        "mysql:host=localhost;dbname=servenow",
        "root",
        ""
    );
    $conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $conn->exec("set names utf8mb4");
    
    $results['tests'][] = [
        'name' => 'Database Connection',
        'status' => 'success',
        'message' => 'Successfully connected to database'
    ];
} catch(PDOException $e) {
    $results['tests'][] = [
        'name' => 'Database Connection',
        'status' => 'error',
        'message' => 'Connection failed: ' . $e->getMessage()
    ];
    $results['overall_status'] = 'error';
}

// Test 2: Check Tables Exist
if (isset($conn)) {
    try {
        $tables = ['users', 'service_providers', 'service_categories', 'service_requests', 'ratings', 'messages', 'notifications'];
        $missingTables = [];
        
        foreach ($tables as $table) {
            $stmt = $conn->prepare("SHOW TABLES LIKE :table");
            $stmt->execute([':table' => $table]);
            if ($stmt->rowCount() == 0) {
                $missingTables[] = $table;
            }
        }
        
        if (empty($missingTables)) {
            $results['tests'][] = [
                'name' => 'Database Tables',
                'status' => 'success',
                'message' => 'All required tables exist'
            ];
        } else {
            $results['tests'][] = [
                'name' => 'Database Tables',
                'status' => 'warning',
                'message' => 'Missing tables: ' . implode(', ', $missingTables)
            ];
            $results['overall_status'] = 'warning';
        }
    } catch (Exception $e) {
        $results['tests'][] = [
            'name' => 'Database Tables',
            'status' => 'error',
            'message' => 'Error checking tables: ' . $e->getMessage()
        ];
        $results['overall_status'] = 'error';
    }
    
    // Test 3: Check Categories Data
    try {
        $stmt = $conn->query("SELECT COUNT(*) as count FROM service_categories WHERE is_active = 1");
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        $count = $row['count'];
        
        if ($count > 0) {
            $results['tests'][] = [
                'name' => 'Service Categories',
                'status' => 'success',
                'message' => "Found {$count} active categories"
            ];
        } else {
            $results['tests'][] = [
                'name' => 'Service Categories',
                'status' => 'warning',
                'message' => 'No categories found. Please import the database.'
            ];
            $results['overall_status'] = 'warning';
        }
    } catch (Exception $e) {
        $results['tests'][] = [
            'name' => 'Service Categories',
            'status' => 'error',
            'message' => 'Error: ' . $e->getMessage()
        ];
        $results['overall_status'] = 'error';
    }
    
    // Test 4: Check Users Data
    try {
        $stmt = $conn->query("SELECT COUNT(*) as count FROM users WHERE is_active = 1");
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        $count = $row['count'];
        
        $results['tests'][] = [
            'name' => 'Users Table',
            'status' => 'success',
            'message' => "Found {$count} active users"
        ];
    } catch (Exception $e) {
        $results['tests'][] = [
            'name' => 'Users Table',
            'status' => 'error',
            'message' => 'Error: ' . $e->getMessage()
        ];
        $results['overall_status'] = 'error';
    }
    
    // Test 5: Check Service Providers Data
    try {
        $stmt = $conn->query("SELECT COUNT(*) as count FROM service_providers WHERE is_active = 1");
        $row = $stmt->fetch(PDO::FETCH_ASSOC);
        $count = $row['count'];
        
        $results['tests'][] = [
            'name' => 'Service Providers',
            'status' => 'success',
            'message' => "Found {$count} active providers"
        ];
    } catch (Exception $e) {
        $results['tests'][] = [
            'name' => 'Service Providers',
            'status' => 'error',
            'message' => 'Error: ' . $e->getMessage()
        ];
        $results['overall_status'] = 'error';
    }
    
    // Test 6: API Files Exist
    $apiFiles = [
        'categories/list.php',
        'requests/list.php',
        'providers/search.php',
        'auth/login.php',
        'auth/register.php'
    ];
    
    $missingFiles = [];
    foreach ($apiFiles as $file) {
        if (!file_exists(__DIR__ . '/api/' . $file)) {
            $missingFiles[] = $file;
        }
    }
    
    if (empty($missingFiles)) {
        $results['tests'][] = [
            'name' => 'API Files',
            'status' => 'success',
            'message' => 'All required API files exist'
        ];
    } else {
        $results['tests'][] = [
            'name' => 'API Files',
            'status' => 'warning',
            'message' => 'Missing files: ' . implode(', ', $missingFiles)
        ];
        $results['overall_status'] = 'warning';
    }
}

// Test 7: PHP Version
$phpVersion = phpversion();
$results['tests'][] = [
    'name' => 'PHP Version',
    'status' => version_compare($phpVersion, '7.0', '>=') ? 'success' : 'warning',
    'message' => "PHP Version: {$phpVersion}"
];

// Test 8: Required PHP Extensions
$requiredExtensions = ['pdo', 'pdo_mysql', 'json', 'mbstring'];
$missingExtensions = [];

foreach ($requiredExtensions as $ext) {
    if (!extension_loaded($ext)) {
        $missingExtensions[] = $ext;
    }
}

if (empty($missingExtensions)) {
    $results['tests'][] = [
        'name' => 'PHP Extensions',
        'status' => 'success',
        'message' => 'All required extensions loaded'
    ];
} else {
    $results['tests'][] = [
        'name' => 'PHP Extensions',
        'status' => 'error',
        'message' => 'Missing extensions: ' . implode(', ', $missingExtensions)
    ];
    $results['overall_status'] = 'error';
}

// Add summary
$successCount = count(array_filter($results['tests'], function($test) {
    return $test['status'] === 'success';
}));

$results['summary'] = [
    'total_tests' => count($results['tests']),
    'passed' => $successCount,
    'overall_status' => $results['overall_status']
];

echo json_encode($results, JSON_PRETTY_PRINT);
?>

