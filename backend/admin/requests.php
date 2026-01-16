<?php
require_once 'config.php';
requireLogin();

// Get requests
$filter = $_GET['filter'] ?? 'all';
$query = "SELECT sr.*, u.name as user_name, u.email as user_email, 
          sp.name as provider_name, sp.email as provider_email
          FROM service_requests sr
          LEFT JOIN users u ON sr.user_id = u.id
          LEFT JOIN service_providers sp ON sr.provider_id = sp.id
          WHERE 1=1";

if ($filter !== 'all') {
    $query .= " AND sr.status = :status";
}

$query .= " ORDER BY sr.created_at DESC";

$stmt = $pdo->prepare($query);
if ($filter !== 'all') {
    $stmt->execute([':status' => $filter]);
} else {
    $stmt->execute();
}
$requests = $stmt->fetchAll(PDO::FETCH_ASSOC);
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Service Requests - ServNow Admin</title>
    <link rel="stylesheet" href="assets/style.css">
</head>
<body>
    <?php include 'includes/header.php'; ?>
    <?php include 'includes/sidebar.php'; ?>

    <div class="main-content">
        <div class="page-header">
            <h1>Service Requests</h1>
            <p>Monitor all service requests</p>
        </div>

        <div class="card">
            <div class="card-header">
                <h2>All Requests (<?php echo count($requests); ?>)</h2>
                <form method="GET">
                    <select name="filter" class="form-control" onchange="this.form.submit()">
                        <option value="all" <?php echo $filter === 'all' ? 'selected' : ''; ?>>All Statuses</option>
                        <option value="pending" <?php echo $filter === 'pending' ? 'selected' : ''; ?>>Pending</option>
                        <option value="accepted" <?php echo $filter === 'accepted' ? 'selected' : ''; ?>>Accepted</option>
                        <option value="in_progress" <?php echo $filter === 'in_progress' ? 'selected' : ''; ?>>In Progress</option>
                        <option value="completed" <?php echo $filter === 'completed' ? 'selected' : ''; ?>>Completed</option>
                        <option value="cancelled" <?php echo $filter === 'cancelled' ? 'selected' : ''; ?>>Cancelled</option>
                    </select>
                </form>
            </div>
            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Customer</th>
                            <th>Category</th>
                            <th>Title</th>
                            <th>Provider</th>
                            <th>Status</th>
                            <th>Price</th>
                            <th>Date</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($requests as $request): ?>
                        <tr>
                            <td>#<?php echo $request['id']; ?></td>
                            <td><?php echo htmlspecialchars($request['user_name']); ?></td>
                            <td><?php echo htmlspecialchars($request['category']); ?></td>
                            <td><?php echo htmlspecialchars($request['title']); ?></td>
                            <td><?php echo $request['provider_name'] ? htmlspecialchars($request['provider_name']) : '-'; ?></td>
                            <td>
                                <span class="badge badge-<?php echo $request['status']; ?>">
                                    <?php echo ucfirst(str_replace('_', ' ', $request['status'])); ?>
                                </span>
                            </td>
                            <td>LKR <?php echo number_format($request['final_price'] ?? $request['estimated_price'] ?? 0, 2); ?></td>
                            <td><?php echo date('M d, Y H:i', strtotime($request['created_at'])); ?></td>
                        </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</body>
</html>

