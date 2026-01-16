<?php
require_once 'config.php';
requireLogin();

// Get filter parameters
$fromDate = $_GET['from_date'] ?? date('Y-m-01'); // First day of current month
$toDate = $_GET['to_date'] ?? date('Y-m-d'); // Today
$category = $_GET['category'] ?? 'all';
$status = $_GET['status'] ?? 'completed';

// Build query
$query = "SELECT sr.*, 
          u.name as user_name, u.email as user_email, u.phone as user_phone,
          sp.name as provider_name, sp.email as provider_email, sp.phone as provider_phone,
          sp.service_category
          FROM service_requests sr
          LEFT JOIN users u ON sr.user_id = u.id
          LEFT JOIN service_providers sp ON sr.provider_id = sp.id
          WHERE DATE(sr.created_at) BETWEEN :from_date AND :to_date";

if ($category !== 'all') {
    $query .= " AND sr.category = :category";
}

if ($status !== 'all') {
    $query .= " AND sr.status = :status";
}

$query .= " ORDER BY sr.created_at DESC";

$stmt = $pdo->prepare($query);
$params = [':from_date' => $fromDate, ':to_date' => $toDate];

if ($category !== 'all') {
    $params[':category'] = $category;
}

if ($status !== 'all') {
    $params[':status'] = $status;
}

$stmt->execute($params);
$reports = $stmt->fetchAll(PDO::FETCH_ASSOC);

// Get categories for dropdown
$categories = $pdo->query("SELECT DISTINCT name FROM service_categories ORDER BY name")->fetchAll(PDO::FETCH_COLUMN);

// Calculate totals
$totalCompleted = 0;
$totalRevenue = 0;
foreach ($reports as $report) {
    if ($report['status'] === 'completed') {
        $totalCompleted++;
        $totalRevenue += floatval($report['final_price'] ?? $report['estimated_price'] ?? 0);
    }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reports - ServNow Admin</title>
    <link rel="stylesheet" href="assets/style.css">
    <style>
        .filter-card {
            background: white;
            border-radius: 8px;
            padding: 20px;
            margin-bottom: 20px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        .filter-form {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            align-items: end;
        }
        .form-group {
            display: flex;
            flex-direction: column;
        }
        .form-group label {
            margin-bottom: 5px;
            font-weight: 500;
            color: #555;
        }
        .form-control {
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 14px;
        }
        .btn-filter {
            background: #2196f3;
            color: white;
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-weight: 500;
            transition: background 0.3s;
        }
        .btn-filter:hover {
            background: #1976d2;
        }
        .btn-download {
            background: #4caf50;
            color: white;
            padding: 10px 20px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-weight: 500;
            text-decoration: none;
            display: inline-block;
            transition: background 0.3s;
        }
        .btn-download:hover {
            background: #45a049;
        }
        .summary-cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
            margin-bottom: 20px;
        }
        .summary-card {
            background: white;
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        .summary-card h3 {
            font-size: 14px;
            color: #666;
            margin-bottom: 10px;
        }
        .summary-card .value {
            font-size: 28px;
            font-weight: bold;
            color: #2196f3;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            background: white;
            border-radius: 8px;
            overflow: hidden;
        }
        thead {
            background: #2196f3;
            color: white;
        }
        th, td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #eee;
        }
        th {
            font-weight: 600;
        }
        tbody tr:hover {
            background: #f5f7fa;
        }
        .status-badge {
            padding: 4px 12px;
            border-radius: 12px;
            font-size: 12px;
            font-weight: 500;
        }
        .status-completed {
            background: #4caf50;
            color: white;
        }
        .status-pending {
            background: #ff9800;
            color: white;
        }
        .status-in_progress {
            background: #2196f3;
            color: white;
        }
        .status-cancelled {
            background: #f44336;
            color: white;
        }
        .no-results {
            text-align: center;
            padding: 40px;
            color: #999;
        }
    </style>
</head>
<body>
    <?php include 'includes/header.php'; ?>
    <?php include 'includes/sidebar.php'; ?>

    <div class="main-content">
        <div class="page-header">
            <h1>📊 Reports</h1>
            <p>Generate and download service reports</p>
        </div>

        <!-- Filters -->
        <div class="filter-card">
            <form method="GET" class="filter-form" id="filterForm">
                <div class="form-group">
                    <label>From Date</label>
                    <input type="date" name="from_date" class="form-control" value="<?php echo htmlspecialchars($fromDate); ?>" required>
                </div>
                <div class="form-group">
                    <label>To Date</label>
                    <input type="date" name="to_date" class="form-control" value="<?php echo htmlspecialchars($toDate); ?>" required>
                </div>
                <div class="form-group">
                    <label>Category</label>
                    <select name="category" class="form-control">
                        <option value="all" <?php echo $category === 'all' ? 'selected' : ''; ?>>All Categories</option>
                        <?php foreach ($categories as $cat): ?>
                            <option value="<?php echo htmlspecialchars($cat); ?>" <?php echo $category === $cat ? 'selected' : ''; ?>>
                                <?php echo htmlspecialchars($cat); ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>
                <div class="form-group">
                    <label>Status</label>
                    <select name="status" class="form-control">
                        <option value="all" <?php echo $status === 'all' ? 'selected' : ''; ?>>All Status</option>
                        <option value="completed" <?php echo $status === 'completed' ? 'selected' : ''; ?>>Completed</option>
                        <option value="pending" <?php echo $status === 'pending' ? 'selected' : ''; ?>>Pending</option>
                        <option value="in_progress" <?php echo $status === 'in_progress' ? 'selected' : ''; ?>>In Progress</option>
                        <option value="cancelled" <?php echo $status === 'cancelled' ? 'selected' : ''; ?>>Cancelled</option>
                    </select>
                </div>
                <div class="form-group">
                    <button type="submit" class="btn-filter">🔍 Filter</button>
                </div>
                <div class="form-group">
                    <a href="export_pdf.php?<?php echo http_build_query($_GET); ?>" class="btn-download" target="_blank">
                        📄 Download PDF
                    </a>
                </div>
            </form>
        </div>

        <!-- Summary Cards -->
        <div class="summary-cards">
            <div class="summary-card">
                <h3>Total Services</h3>
                <div class="value"><?php echo count($reports); ?></div>
            </div>
            <div class="summary-card">
                <h3>Completed Services</h3>
                <div class="value"><?php echo $totalCompleted; ?></div>
            </div>
            <div class="summary-card">
                <h3>Total Revenue</h3>
                <div class="value">LKR <?php echo number_format($totalRevenue, 2); ?></div>
            </div>
            <div class="summary-card">
                <h3>Average Price</h3>
                <div class="value">LKR <?php echo $totalCompleted > 0 ? number_format($totalRevenue / $totalCompleted, 2) : '0.00'; ?></div>
            </div>
        </div>

        <!-- Results Table -->
        <div class="card">
            <div class="card-header">
                <h2>Service Report Results (<?php echo count($reports); ?> services)</h2>
            </div>
            <div class="card-body">
                <?php if (empty($reports)): ?>
                    <div class="no-results">
                        <p>No services found for the selected filters.</p>
                    </div>
                <?php else: ?>
                    <div style="overflow-x: auto;">
                        <table>
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Date</th>
                                    <th>Category</th>
                                    <th>Customer</th>
                                    <th>Provider</th>
                                    <th>Title</th>
                                    <th>Status</th>
                                    <th>Price</th>
                                </tr>
                            </thead>
                            <tbody>
                                <?php foreach ($reports as $report): ?>
                                    <tr>
                                        <td>#<?php echo $report['id']; ?></td>
                                        <td><?php echo date('M d, Y', strtotime($report['created_at'])); ?></td>
                                        <td><?php echo htmlspecialchars($report['category']); ?></td>
                                        <td>
                                            <div><?php echo htmlspecialchars($report['user_name'] ?? 'N/A'); ?></div>
                                            <small style="color: #666;"><?php echo htmlspecialchars($report['user_email'] ?? ''); ?></small>
                                        </td>
                                        <td>
                                            <?php if ($report['provider_name']): ?>
                                                <div><?php echo htmlspecialchars($report['provider_name']); ?></div>
                                                <small style="color: #666;"><?php echo htmlspecialchars($report['provider_email'] ?? ''); ?></small>
                                            <?php else: ?>
                                                <span style="color: #999;">Not assigned</span>
                                            <?php endif; ?>
                                        </td>
                                        <td><?php echo htmlspecialchars(substr($report['title'], 0, 30)) . (strlen($report['title']) > 30 ? '...' : ''); ?></td>
                                        <td>
                                            <span class="status-badge status-<?php echo $report['status']; ?>">
                                                <?php echo ucfirst(str_replace('_', ' ', $report['status'])); ?>
                                            </span>
                                        </td>
                                        <td>
                                            <?php 
                                            $price = $report['final_price'] ?? $report['estimated_price'] ?? 0;
                                            echo 'LKR ' . number_format($price, 2);
                                            ?>
                                        </td>
                                    </tr>
                                <?php endforeach; ?>
                            </tbody>
                        </table>
                    </div>
                <?php endif; ?>
            </div>
        </div>
    </div>
</body>
</html>

