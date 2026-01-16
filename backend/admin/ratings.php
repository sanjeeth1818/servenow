<?php
require_once 'config.php';
requireLogin();

// Get ratings with user and provider info
$query = "
    SELECT r.*, 
           u.name as user_name, u.email as user_email,
           sp.name as provider_name, sp.email as provider_email,
           sr.title as request_title, sr.category
    FROM ratings r
    LEFT JOIN users u ON r.user_id = u.id
    LEFT JOIN service_providers sp ON r.provider_id = sp.id
    LEFT JOIN service_requests sr ON r.service_request_id = sr.id
    ORDER BY r.created_at DESC
";
$ratings = $pdo->query($query)->fetchAll(PDO::FETCH_ASSOC);
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Ratings & Reviews - ServNow Admin</title>
    <link rel="stylesheet" href="assets/style.css">
</head>
<body>
    <?php include 'includes/header.php'; ?>
    <?php include 'includes/sidebar.php'; ?>

    <div class="main-content">
        <div class="page-header">
            <h1>Ratings & Reviews</h1>
            <p>Monitor customer feedback and provider ratings</p>
        </div>

        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon" style="background: #fff3e0;">
                    <span style="color: #ff9800;">⭐</span>
                </div>
                <div class="stat-info">
                    <h3><?php echo count($ratings); ?></h3>
                    <p>Total Reviews</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background: #e8f5e9;">
                    <span style="color: #4caf50;">📈</span>
                </div>
                <div class="stat-info">
                    <h3><?php echo $ratings ? round(array_sum(array_column($ratings, 'rating')) / count($ratings), 1) : 0; ?></h3>
                    <p>Average Rating</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background: #e3f2fd;">
                    <span style="color: #2196f3;">👍</span>
                </div>
                <div class="stat-info">
                    <h3><?php echo count(array_filter($ratings, function($r) { return $r['rating'] >= 4; })); ?></h3>
                    <p>Positive Reviews (4+ stars)</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background: #ffebee;">
                    <span style="color: #f44336;">👎</span>
                </div>
                <div class="stat-info">
                    <h3><?php echo count(array_filter($ratings, function($r) { return $r['rating'] <= 2; })); ?></h3>
                    <p>Negative Reviews (≤2 stars)</p>
                </div>
            </div>
        </div>

        <div class="card">
            <div class="card-header">
                <h2>All Ratings & Reviews (<?php echo count($ratings); ?>)</h2>
            </div>
            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Customer</th>
                            <th>Provider</th>
                            <th>Service</th>
                            <th>Rating</th>
                            <th>Review</th>
                            <th>Date</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($ratings as $rating): ?>
                        <tr>
                            <td>#<?php echo $rating['id']; ?></td>
                            <td>
                                <div>
                                    <strong><?php echo htmlspecialchars($rating['user_name']); ?></strong><br>
                                    <small><?php echo htmlspecialchars($rating['user_email']); ?></small>
                                </div>
                            </td>
                            <td>
                                <div>
                                    <strong><?php echo htmlspecialchars($rating['provider_name']); ?></strong><br>
                                    <small><?php echo htmlspecialchars($rating['provider_email']); ?></small>
                                </div>
                            </td>
                            <td>
                                <div>
                                    <strong><?php echo htmlspecialchars($rating['request_title']); ?></strong><br>
                                    <small><?php echo htmlspecialchars($rating['category']); ?></small>
                                </div>
                            </td>
                            <td>
                                <div class="rating-display">
                                    <?php for($i = 1; $i <= 5; $i++): ?>
                                        <span style="color: <?php echo $i <= $rating['rating'] ? '#ffc107' : '#ddd'; ?>;">★</span>
                                    <?php endfor; ?>
                                    <br>
                                    <small><?php echo $rating['rating']; ?>/5</small>
                                </div>
                            </td>
                            <td>
                                <div style="max-width: 300px;">
                                    <?php echo $rating['review'] ? htmlspecialchars($rating['review']) : '<em>No review text</em>'; ?>
                                </div>
                            </td>
                            <td><?php echo date('M d, Y H:i', strtotime($rating['created_at'])); ?></td>
                        </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <style>
        .rating-display {
            text-align: center;
        }
        .rating-display span {
            font-size: 18px;
        }
    </style>
</body>
</html>
