<?php
require_once 'config.php';
requireLogin();
require_once '../api/utils/email_service.php';

// Handle actions
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $action = $_POST['action'] ?? '';
    $providerId = $_POST['provider_id'] ?? 0;

    if ($action === 'verify' && $providerId) {
        try {
            // Get provider details
            $provider = $pdo->prepare("SELECT name, email FROM service_providers WHERE id = ?");
            $provider->execute([$providerId]);
            $providerData = $provider->fetch(PDO::FETCH_ASSOC);
            
            if (!$providerData) {
                header('Location: providers.php?error=' . urlencode('Provider not found'));
                exit();
            }
            
            // Update verification status
            $stmt = $pdo->prepare("UPDATE service_providers SET is_verified = 1 WHERE id = ?");
            $stmt->execute([$providerId]);
            
            // Retrieve temporary password for email sending
            $password = null;
            try {
                $tempPassStmt = $pdo->prepare("SELECT temp_password FROM provider_password_temp WHERE provider_id = ?");
                $tempPassStmt->execute([$providerId]);
                $tempPassData = $tempPassStmt->fetch(PDO::FETCH_ASSOC);
                
                if ($tempPassData) {
                    // Decode the password
                    $password = base64_decode($tempPassData['temp_password']);
                    
                    // Delete the temporary password after use
                    $deleteStmt = $pdo->prepare("DELETE FROM provider_password_temp WHERE provider_id = ?");
                    $deleteStmt->execute([$providerId]);
                }
            } catch (Exception $e) {
                error_log("Could not retrieve temp password: " . $e->getMessage());
            }
            
            // If password not found, use a message instead
            if (!$password) {
                $password = "Please use the password you created during registration";
            }
            
            // Send approval email with credentials
            $emailService = new EmailService();
            $emailService->sendProviderApprovalEmail($providerData['email'], $providerData['name'], $password);
            
        } catch (Exception $e) {
            error_log("Error approving provider: " . $e->getMessage());
        }
        
        header('Location: providers.php?success=verified');
        exit();
    } elseif ($action === 'toggle_status' && $providerId) {
        $stmt = $pdo->prepare("UPDATE service_providers SET is_active = NOT is_active WHERE id = ?");
        $stmt->execute([$providerId]);
        header('Location: providers.php?success=updated');
        exit();
    }
}

// Handle recalculate jobs action
if (isset($_GET['recalculate']) && $_GET['recalculate'] === 'all') {
    // Recalculate total_jobs for all providers based on actual completed requests
    $recalcQuery = "UPDATE service_providers sp
                    SET sp.total_jobs = (
                        SELECT COUNT(*) 
                        FROM service_requests sr 
                        WHERE sr.provider_id = sp.id 
                        AND sr.status = 'completed'
                    )";
    $pdo->exec($recalcQuery);
    header('Location: providers.php?success=recalculated');
    exit();
}

// Get providers with actual completed jobs count
$filter = $_GET['filter'] ?? 'all';
$search = $_GET['search'] ?? '';

$query = "SELECT sp.*, 
          (SELECT COUNT(*) FROM service_requests WHERE provider_id = sp.id AND status = 'completed') as actual_completed_jobs
          FROM service_providers sp WHERE 1=1";
$params = [];

if ($filter === 'pending') {
    $query .= " AND sp.is_verified = 0";
} elseif ($filter === 'verified') {
    $query .= " AND sp.is_verified = 1";
}

if ($search) {
    $query .= " AND (sp.name LIKE ? OR sp.email LIKE ? OR sp.service_category LIKE ?)";
    $searchTerm = "%$search%";
    $params = [$searchTerm, $searchTerm, $searchTerm];
}

$query .= " ORDER BY sp.created_at DESC";
$stmt = $pdo->prepare($query);
$stmt->execute($params);
$providers = $stmt->fetchAll(PDO::FETCH_ASSOC);
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Service Providers - ServNow Admin</title>
    <link rel="stylesheet" href="assets/style.css">
</head>
<body>
    <?php include 'includes/header.php'; ?>
    <?php include 'includes/sidebar.php'; ?>

    <div class="main-content">
        <div class="page-header">
            <h1>Service Providers Management</h1>
            <p>Manage and verify service providers</p>
        </div>

        <?php if (isset($_GET['success'])): ?>
            <div class="alert alert-success">
                <?php 
                if ($_GET['success'] === 'verified') {
                    echo 'Provider verified successfully!';
                } elseif ($_GET['success'] === 'recalculated') {
                    echo 'Job counts recalculated successfully!';
                } else {
                    echo 'Status updated successfully!';
                }
                ?>
            </div>
        <?php endif; ?>

        <div class="card">
            <div class="card-header">
                <h2>All Providers (<?php echo count($providers); ?>)</h2>
                <div style="display: flex; gap: 10px; align-items: center;">
                    <a href="?recalculate=all" class="btn btn-secondary" onclick="return confirm('Recalculate job counts for all providers? This will sync counts with actual completed requests.');" style="text-decoration: none;">
                        🔄 Recalculate Jobs
                    </a>
                    <form method="GET" style="display: flex; gap: 10px;">
                        <select name="filter" class="form-control" onchange="this.form.submit()">
                            <option value="all" <?php echo $filter === 'all' ? 'selected' : ''; ?>>All</option>
                            <option value="pending" <?php echo $filter === 'pending' ? 'selected' : ''; ?>>Pending Verification</option>
                            <option value="verified" <?php echo $filter === 'verified' ? 'selected' : ''; ?>>Verified</option>
                        </select>
                        <input type="text" name="search" placeholder="Search providers..." 
                               value="<?php echo htmlspecialchars($search); ?>" 
                               class="form-control" style="width: 250px;">
                        <button type="submit" class="btn btn-primary">Search</button>
                    </form>
                </div>
            </div>
            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Name</th>
                            <th>Email</th>
                            <th>Category</th>
                            <th>Experience</th>
                            <th>Hourly Rate</th>
                            <th>Rating</th>
                            <th>Jobs</th>
                            <th>Status</th>
                            <th>Verified</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($providers as $provider): ?>
                        <tr>
                            <td>#<?php echo $provider['id']; ?></td>
                            <td><?php echo htmlspecialchars($provider['name']); ?></td>
                            <td><?php echo htmlspecialchars($provider['email']); ?></td>
                            <td><?php echo htmlspecialchars($provider['service_category']); ?></td>
                            <td><?php echo $provider['experience_years']; ?> years</td>
                            <td>LKR <?php echo number_format($provider['hourly_rate'] ?? 0, 0); ?></td>
                            <td>⭐ <?php echo number_format($provider['rating'], 1); ?></td>
                            <td>
                                <?php echo $provider['total_jobs']; ?>
                                <?php if (isset($provider['actual_completed_jobs']) && $provider['actual_completed_jobs'] != $provider['total_jobs']): ?>
                                    <span style="color: #ff9800; font-size: 11px;" title="Actual count: <?php echo $provider['actual_completed_jobs']; ?>">⚠️</span>
                                <?php endif; ?>
                            </td>
                            <td>
                                <span class="badge <?php echo $provider['is_active'] ? 'badge-completed' : 'badge-cancelled'; ?>">
                                    <?php echo $provider['is_active'] ? 'Active' : 'Inactive'; ?>
                                </span>
                            </td>
                            <td>
                                <span class="badge <?php echo $provider['is_verified'] ? 'badge-completed' : 'badge-pending'; ?>">
                                    <?php echo $provider['is_verified'] ? 'Verified' : 'Pending'; ?>
                                </span>
                            </td>
                            <td class="actions">
                                <?php if (!$provider['is_verified']): ?>
                                <form method="POST" style="display: inline;">
                                    <input type="hidden" name="provider_id" value="<?php echo $provider['id']; ?>">
                                    <input type="hidden" name="action" value="verify">
                                    <button type="submit" class="btn btn-sm btn-success">Verify</button>
                                </form>
                                <?php endif; ?>
                                <form method="POST" style="display: inline;">
                                    <input type="hidden" name="provider_id" value="<?php echo $provider['id']; ?>">
                                    <input type="hidden" name="action" value="toggle_status">
                                    <button type="submit" class="btn btn-sm <?php echo $provider['is_active'] ? 'btn-danger' : 'btn-success'; ?>">
                                        <?php echo $provider['is_active'] ? 'Deactivate' : 'Activate'; ?>
                                    </button>
                                </form>
                            </td>
                        </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</body>
</html>

