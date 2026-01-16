<?php
require_once 'config.php';
requireLogin();
require_once '../api/utils/email_service.php';

// Handle approval/rejection actions
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $action = $_POST['action'] ?? '';
    $providerId = $_POST['provider_id'] ?? 0;
    $rejectionReason = $_POST['rejection_reason'] ?? '';

    if ($action === 'approve' && $providerId) {
        try {
            // Get provider details including password (we need to send credentials)
            $provider = $pdo->prepare("SELECT name, email, password FROM service_providers WHERE id = ?");
            $provider->execute([$providerId]);
            $providerData = $provider->fetch(PDO::FETCH_ASSOC);
            
            if (!$providerData) {
                header('Location: approval.php?error=' . urlencode('Provider not found'));
                exit();
            }
            
            // Update verification status
            $stmt = $pdo->prepare("UPDATE service_providers SET is_verified = 1, updated_at = NOW() WHERE id = ?");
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
            
            // Create notification for provider
            if ($providerData) {
                $notifyStmt = $pdo->prepare("INSERT INTO notifications (user_type, user_id, title, message, type, reference_id) VALUES ('provider', ?, ?, ?, 'verification_approved', ?)");
                $notifyStmt->execute([
                    $providerId,
                    'Account Verified',
                    'Congratulations! Your service provider account has been verified. You can now login and start receiving service requests.',
                    $providerId
                ]);
            }
            
            header('Location: approval.php?success=approved&id=' . $providerId);
            exit();
        } catch (Exception $e) {
            header('Location: approval.php?error=' . urlencode($e->getMessage()));
            exit();
        }
    } elseif ($action === 'reject' && $providerId) {
        try {
            // Get provider details before updating
            $provider = $pdo->prepare("SELECT name, email FROM service_providers WHERE id = ?");
            $provider->execute([$providerId]);
            $providerData = $provider->fetch(PDO::FETCH_ASSOC);
            
            if (!$providerData) {
                header('Location: approval.php?error=' . urlencode('Provider not found'));
                exit();
            }
            
            // Deactivate provider (set is_active = 0 and keep is_verified = 0)
            $stmt = $pdo->prepare("UPDATE service_providers SET is_verified = 0, is_active = 0, updated_at = NOW() WHERE id = ?");
            $stmt->execute([$providerId]);
            
            // Send rejection email
            $emailService = new EmailService();
            $reason = !empty($rejectionReason) ? $rejectionReason : 'Your application did not meet our requirements. Please review your profile and try again.';
            $emailService->sendProviderRejectionEmail($providerData['email'], $providerData['name'], $reason);
            
            // Create notification for provider
            $notifyStmt = $pdo->prepare("INSERT INTO notifications (user_type, user_id, title, message, type, reference_id) VALUES ('provider', ?, ?, ?, 'verification_rejected', ?)");
            $notifyStmt->execute([
                $providerId,
                'Account Verification Rejected',
                $reason,
                $providerId
            ]);
            
            header('Location: approval.php?success=rejected&id=' . $providerId);
            exit();
        } catch (Exception $e) {
            header('Location: approval.php?error=' . urlencode($e->getMessage()));
            exit();
        }
    }
}

// Get pending providers (only active and unverified)
$search = $_GET['search'] ?? '';
$query = "SELECT sp.*, 
          (SELECT COUNT(*) FROM service_requests WHERE provider_id = sp.id) as total_requests
          FROM service_providers sp
          WHERE sp.is_verified = 0 AND sp.is_active = 1";

if ($search) {
    $query .= " AND (sp.name LIKE ? OR sp.email LIKE ? OR sp.service_category LIKE ?)";
    $searchTerm = "%$search%";
    $stmt = $pdo->prepare($query);
    $stmt->execute([$searchTerm, $searchTerm, $searchTerm]);
} else {
    $query .= " ORDER BY sp.created_at ASC";
    $stmt = $pdo->prepare($query);
    $stmt->execute();
}

$pendingProviders = $stmt->fetchAll(PDO::FETCH_ASSOC);

// Get recently approved/rejected (for activity log)
$recentActivity = $pdo->query("
    SELECT sp.*, 
           CASE WHEN sp.is_verified = 1 THEN 'approved' ELSE 'pending' END as action_status
    FROM service_providers sp
    WHERE sp.updated_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
    ORDER BY sp.updated_at DESC
    LIMIT 10
")->fetchAll(PDO::FETCH_ASSOC);
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Service Approval - ServNow Admin</title>
    <link rel="stylesheet" href="assets/style.css">
    <style>
        .approval-card {
            background: white;
            border-radius: 8px;
            padding: 20px;
            margin-bottom: 20px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            border-left: 4px solid #ff9800;
        }
        .approval-card.approved {
            border-left-color: #4caf50;
        }
        .approval-card.rejected {
            border-left-color: #f44336;
        }
        .provider-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 15px;
        }
        .provider-info h3 {
            margin: 0 0 5px 0;
            color: #333;
        }
        .provider-info p {
            margin: 5px 0;
            color: #666;
            font-size: 14px;
        }
        .provider-details {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin: 15px 0;
            padding: 15px;
            background: #f9f9f9;
            border-radius: 5px;
        }
        .detail-item {
            display: flex;
            flex-direction: column;
        }
        .detail-label {
            font-size: 12px;
            color: #888;
            margin-bottom: 5px;
            text-transform: uppercase;
            font-weight: 600;
        }
        .detail-value {
            font-size: 14px;
            color: #333;
            font-weight: 500;
        }
        .action-buttons {
            display: flex;
            gap: 10px;
            margin-top: 15px;
        }
        .btn-approve {
            background: #4caf50;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 5px;
            cursor: pointer;
            font-size: 14px;
            transition: background 0.3s;
        }
        .btn-approve:hover {
            background: #45a049;
        }
        .btn-reject {
            background: #f44336;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 5px;
            cursor: pointer;
            font-size: 14px;
            transition: background 0.3s;
        }
        .btn-reject:hover {
            background: #da190b;
        }
        .btn-view {
            background: #2196f3;
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 5px;
            cursor: pointer;
            font-size: 14px;
            text-decoration: none;
            display: inline-block;
            transition: background 0.3s;
        }
        .btn-view:hover {
            background: #0b7dda;
        }
        .modal {
            display: none;
            position: fixed;
            z-index: 2000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0,0,0,0.5);
        }
        .modal-content {
            background-color: white;
            margin: 5% auto;
            padding: 30px;
            border-radius: 8px;
            width: 90%;
            max-width: 500px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
        }
        .modal-header {
            margin-bottom: 20px;
        }
        .modal-header h3 {
            margin: 0;
            color: #333;
        }
        .form-group {
            margin-bottom: 15px;
        }
        .form-group label {
            display: block;
            margin-bottom: 5px;
            color: #333;
            font-weight: 500;
        }
        .form-group textarea {
            width: 100%;
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 5px;
            resize: vertical;
            min-height: 100px;
            font-family: inherit;
        }
        .modal-actions {
            display: flex;
            gap: 10px;
            justify-content: flex-end;
            margin-top: 20px;
        }
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: #888;
        }
        .empty-state-icon {
            font-size: 64px;
            margin-bottom: 20px;
        }
        .stats-banner {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 20px;
            border-radius: 8px;
            margin-bottom: 30px;
            display: flex;
            justify-content: space-around;
            align-items: center;
        }
        .stat-banner-item {
            text-align: center;
        }
        .stat-banner-item h2 {
            font-size: 32px;
            margin: 0;
        }
        .stat-banner-item p {
            margin: 5px 0 0 0;
            opacity: 0.9;
        }
    </style>
</head>
<body>
    <?php include 'includes/header.php'; ?>
    <?php include 'includes/sidebar.php'; ?>

    <div class="main-content">
        <div class="page-header">
            <h1>Service Provider Approval</h1>
            <p>Review and approve pending service provider applications</p>
        </div>

        <?php if (isset($_GET['success'])): ?>
            <div class="alert alert-success">
                <?php 
                if ($_GET['success'] === 'approved') {
                    echo 'Service provider approved successfully!';
                } elseif ($_GET['success'] === 'rejected') {
                    echo 'Service provider application rejected.';
                }
                ?>
            </div>
        <?php endif; ?>

        <?php if (isset($_GET['error'])): ?>
            <div class="alert alert-danger">
                Error: <?php echo htmlspecialchars($_GET['error']); ?>
            </div>
        <?php endif; ?>

        <!-- Stats Banner -->
        <div class="stats-banner">
            <div class="stat-banner-item">
                <h2><?php echo count($pendingProviders); ?></h2>
                <p>Pending Approvals</p>
            </div>
            <div class="stat-banner-item">
                <h2><?php echo count(array_filter($recentActivity, fn($a) => $a['action_status'] === 'approved')); ?></h2>
                <p>Approved (Last 7 Days)</p>
            </div>
        </div>

        <!-- Search -->
        <div class="card" style="margin-bottom: 20px;">
            <form method="GET" style="display: flex; gap: 10px;">
                <input type="text" name="search" placeholder="Search by name, email, or category..." 
                       value="<?php echo htmlspecialchars($search); ?>" 
                       class="form-control" style="flex: 1;">
                <button type="submit" class="btn btn-primary">Search</button>
                <?php if ($search): ?>
                    <a href="approval.php" class="btn btn-secondary">Clear</a>
                <?php endif; ?>
            </form>
        </div>

        <!-- Pending Approvals -->
        <?php if (empty($pendingProviders)): ?>
            <div class="card">
                <div class="empty-state">
                    <div class="empty-state-icon">✅</div>
                    <h3>All caught up!</h3>
                    <p>There are no pending service provider approvals at this time.</p>
                </div>
            </div>
        <?php else: ?>
            <div class="card">
                <div class="card-header">
                    <h2>Pending Approvals (<?php echo count($pendingProviders); ?>)</h2>
                </div>
                <div style="padding: 20px;">
                    <?php foreach ($pendingProviders as $provider): ?>
                        <div class="approval-card">
                            <div class="provider-header">
                                <div class="provider-info">
                                    <h3><?php echo htmlspecialchars($provider['name']); ?></h3>
                                    <p><strong>Email:</strong> <?php echo htmlspecialchars($provider['email']); ?></p>
                                    <p><strong>Phone:</strong> <?php echo htmlspecialchars($provider['phone'] ?? 'N/A'); ?></p>
                                </div>
                                <div>
                                    <span class="badge badge-pending">Pending Verification</span>
                                </div>
                            </div>

                            <div class="provider-details">
                                <div class="detail-item">
                                    <span class="detail-label">Service Category</span>
                                    <span class="detail-value"><?php echo htmlspecialchars($provider['service_category']); ?></span>
                                </div>
                                <div class="detail-item">
                                    <span class="detail-label">Experience</span>
                                    <span class="detail-value"><?php echo $provider['experience_years']; ?> years</span>
                                </div>
                                <div class="detail-item">
                                    <span class="detail-label">Hourly Rate</span>
                                    <span class="detail-value">LKR <?php echo number_format($provider['hourly_rate'] ?? 0, 2); ?></span>
                                </div>
                                <div class="detail-item">
                                    <span class="detail-label">Registered</span>
                                    <span class="detail-value"><?php echo date('M d, Y', strtotime($provider['created_at'])); ?></span>
                                </div>
                            </div>

                            <?php if ($provider['skills']): ?>
                                <div style="margin: 15px 0;">
                                    <span class="detail-label">Skills:</span>
                                    <p style="margin-top: 5px; color: #333;"><?php echo htmlspecialchars($provider['skills']); ?></p>
                                </div>
                            <?php endif; ?>

                            <?php if ($provider['description']): ?>
                                <div style="margin: 15px 0;">
                                    <span class="detail-label">Description:</span>
                                    <p style="margin-top: 5px; color: #666; line-height: 1.6;"><?php echo nl2br(htmlspecialchars($provider['description'])); ?></p>
                                </div>
                            <?php endif; ?>

                            <?php if ($provider['address']): ?>
                                <div style="margin: 15px 0;">
                                    <span class="detail-label">Address:</span>
                                    <p style="margin-top: 5px; color: #666;"><?php echo htmlspecialchars($provider['address']); ?></p>
                                </div>
                            <?php endif; ?>

                            <div class="action-buttons">
                                <form method="POST" style="display: inline;">
                                    <input type="hidden" name="provider_id" value="<?php echo $provider['id']; ?>">
                                    <input type="hidden" name="action" value="approve">
                                    <button type="submit" class="btn-approve" onclick="return confirm('Are you sure you want to approve this service provider?')">
                                        ✓ Approve
                                    </button>
                                </form>
                                <button type="button" class="btn-reject" onclick="showRejectModal(<?php echo $provider['id']; ?>)">
                                        ✗ Reject
                                    </button>
                                <a href="providers.php?search=<?php echo urlencode($provider['email']); ?>" class="btn-view">
                                    View Full Profile
                                </a>
                            </div>
                        </div>
                    <?php endforeach; ?>
                </div>
            </div>
        <?php endif; ?>

        <!-- Recent Activity -->
        <?php if (!empty($recentActivity)): ?>
            <div class="card" style="margin-top: 30px;">
                <div class="card-header">
                    <h2>Recent Activity (Last 7 Days)</h2>
                </div>
                <div class="table-responsive">
                    <table class="data-table">
                        <thead>
                            <tr>
                                <th>Provider</th>
                                <th>Email</th>
                                <th>Category</th>
                                <th>Status</th>
                                <th>Updated</th>
                            </tr>
                        </thead>
                        <tbody>
                            <?php foreach ($recentActivity as $activity): ?>
                                <tr>
                                    <td><?php echo htmlspecialchars($activity['name']); ?></td>
                                    <td><?php echo htmlspecialchars($activity['email']); ?></td>
                                    <td><?php echo htmlspecialchars($activity['service_category']); ?></td>
                                    <td>
                                        <span class="badge <?php echo $activity['is_verified'] ? 'badge-completed' : 'badge-pending'; ?>">
                                            <?php echo $activity['is_verified'] ? 'Approved' : 'Pending'; ?>
                                        </span>
                                    </td>
                                    <td><?php echo date('M d, Y H:i', strtotime($activity['updated_at'])); ?></td>
                                </tr>
                            <?php endforeach; ?>
                        </tbody>
                    </table>
                </div>
            </div>
        <?php endif; ?>
    </div>

    <!-- Reject Modal -->
    <div id="rejectModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3>Reject Service Provider</h3>
            </div>
            <form method="POST" id="rejectForm">
                <input type="hidden" name="action" value="reject">
                <input type="hidden" name="provider_id" id="rejectProviderId">
                
                <div class="form-group">
                    <label for="rejection_reason">Rejection Reason (Optional):</label>
                    <textarea name="rejection_reason" id="rejection_reason" 
                              placeholder="Provide a reason for rejection (this will be sent to the provider)..."></textarea>
                </div>
                
                <div class="modal-actions">
                    <button type="button" class="btn btn-secondary" onclick="closeRejectModal()">Cancel</button>
                    <button type="submit" class="btn btn-danger" onclick="return confirm('Are you sure you want to reject this application?')">
                        Reject Application
                    </button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function showRejectModal(providerId) {
            document.getElementById('rejectProviderId').value = providerId;
            document.getElementById('rejectModal').style.display = 'block';
        }

        function closeRejectModal() {
            document.getElementById('rejectModal').style.display = 'none';
            document.getElementById('rejectForm').reset();
        }

        // Close modal when clicking outside
        window.onclick = function(event) {
            const modal = document.getElementById('rejectModal');
            if (event.target == modal) {
                closeRejectModal();
            }
        }
    </script>
</body>
</html>

