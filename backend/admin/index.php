<?php
require_once 'config.php';
requireLogin();

// Get statistics
$statsQuery = "
    SELECT 
        (SELECT COUNT(*) FROM users WHERE is_active = 1) as total_users,
        (SELECT COUNT(*) FROM service_providers WHERE is_active = 1) as total_providers,
        (SELECT COUNT(*) FROM service_providers WHERE is_verified = 0) as pending_providers,
        (SELECT COUNT(*) FROM service_requests) as total_requests,
        (SELECT COUNT(*) FROM service_requests WHERE status = 'pending') as pending_requests,
        (SELECT COUNT(*) FROM service_requests WHERE status = 'completed') as completed_requests,
        (SELECT COALESCE(ROUND(SUM(estimated_price) * 0.05, 2), 0) FROM service_requests WHERE status = 'completed') as admin_revenue
";
$stats = $pdo->query($statsQuery)->fetch(PDO::FETCH_ASSOC);

// Get recent requests
$recentRequests = $pdo->query("
    SELECT sr.*, u.name as user_name, sp.name as provider_name 
    FROM service_requests sr
    LEFT JOIN users u ON sr.user_id = u.id
    LEFT JOIN service_providers sp ON sr.provider_id = sp.id
    ORDER BY sr.created_at DESC
    LIMIT 10
")->fetchAll(PDO::FETCH_ASSOC);
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - ServNow Admin</title>
    <link rel="stylesheet" href="assets/style.css">
</head>
<body>
    <?php include 'includes/header.php'; ?>
    <?php include 'includes/sidebar.php'; ?>

    <div class="main-content">
        <div class="page-header">
            <h1>Dashboard</h1>
            <p>Welcome back, <?php echo htmlspecialchars($_SESSION['admin_name']); ?></p>
        </div>

        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon" style="background: #e3f2fd;">
                    <span style="color: #2196f3;">👥</span>
                </div>
                <div class="stat-info">
                    <h3><?php echo number_format($stats['total_users']); ?></h3>
                    <p>Total Customers</p>
                </div>
            </div>

            <div class="stat-card">
                <div class="stat-icon" style="background: #e8f5e9;">
                    <span style="color: #4caf50;">🔧</span>
                </div>
                <div class="stat-info">
                    <h3><?php echo number_format($stats['total_providers']); ?></h3>
                    <p>Service Providers</p>
                </div>
            </div>

            <div class="stat-card">
                <div class="stat-icon" style="background: #fff3e0;">
                    <span style="color: #ff9800;">⏳</span>
                </div>
                <div class="stat-info">
                    <h3><?php echo number_format($stats['pending_providers']); ?></h3>
                    <p>Pending Verifications</p>
                </div>
            </div>

            <div class="stat-card">
                <div class="stat-icon" style="background: #fce4ec;">
                    <span style="color: #e91e63;">📋</span>
                </div>
                <div class="stat-info">
                    <h3><?php echo number_format($stats['total_requests']); ?></h3>
                    <p>Total Requests</p>
                </div>
            </div>

            <div class="stat-card">
                <div class="stat-icon" style="background: #f3e5f5;">
                    <span style="color: #9c27b0;">✓</span>
                </div>
                <div class="stat-info">
                    <h3><?php echo number_format($stats['completed_requests']); ?></h3>
                    <p>Completed Jobs</p>
                </div>
            </div>

            <div class="stat-card">
                <div class="stat-icon" style="background: #e0f2f1;">
                    <span style="color: #009688;">💰</span>
                </div>
                <div class="stat-info">
                    <h3>LKR <?php echo number_format($stats['admin_revenue'], 2); ?></h3>
                    <p>Admin Revenue (5%)</p>
                </div>
            </div>
        </div>

        <div class="card" style="margin-top: 30px;">
            <div class="card-header">
                <h2>Recent Service Requests</h2>
            </div>
            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Customer</th>
                            <th>Category</th>
                            <th>Provider</th>
                            <th>Status</th>
                            <th>Price</th>
                            <th>Date</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($recentRequests as $request): ?>
                        <tr>
                            <td>#<?php echo $request['id']; ?></td>
                            <td><?php echo htmlspecialchars($request['user_name']); ?></td>
                            <td><?php echo htmlspecialchars($request['category']); ?></td>
                            <td><?php echo $request['provider_name'] ? htmlspecialchars($request['provider_name']) : '-'; ?></td>
                            <td>
                                <span class="badge badge-<?php echo $request['status']; ?>">
                                    <?php echo ucfirst($request['status']); ?>
                                </span>
                            </td>
                            <td>LKR <?php echo number_format($request['final_price'] ?? $request['estimated_price'] ?? 0, 2); ?></td>
                            <td><?php echo date('M d, Y', strtotime($request['created_at'])); ?></td>
                        </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</body>
</html>

