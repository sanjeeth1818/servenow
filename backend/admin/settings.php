<?php
require_once 'config.php';
requireLogin();

$success = '';
$error = '';

// Handle password change
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $action = $_POST['action'] ?? '';
    
    if ($action === 'change_password') {
        $currentPassword = $_POST['current_password'] ?? '';
        $newPassword = $_POST['new_password'] ?? '';
        $confirmPassword = $_POST['confirm_password'] ?? '';
        
        if (empty($currentPassword) || empty($newPassword) || empty($confirmPassword)) {
            $error = 'All password fields are required';
        } elseif ($newPassword !== $confirmPassword) {
            $error = 'New passwords do not match';
        } elseif (strlen($newPassword) < 6) {
            $error = 'New password must be at least 6 characters';
        } else {
            // Get current admin
            $stmt = $pdo->prepare("SELECT * FROM admins WHERE id = ?");
            $stmt->execute([$_SESSION['admin_id']]);
            $admin = $stmt->fetch(PDO::FETCH_ASSOC);
            
            if ($admin && password_verify($currentPassword, $admin['password'])) {
                $hashedPassword = password_hash($newPassword, PASSWORD_BCRYPT);
                $updateStmt = $pdo->prepare("UPDATE admins SET password = ? WHERE id = ?");
                $updateStmt->execute([$hashedPassword, $_SESSION['admin_id']]);
                $success = 'Password updated successfully';
            } else {
                $error = 'Current password is incorrect';
            }
        }
    } elseif ($action === 'update_profile') {
        $name = $_POST['name'] ?? '';
        $email = $_POST['email'] ?? '';
        
        if (empty($name) || empty($email)) {
            $error = 'Name and email are required';
        } else {
            // Check if email already exists (excluding current admin)
            $stmt = $pdo->prepare("SELECT id FROM admins WHERE email = ? AND id != ?");
            $stmt->execute([$email, $_SESSION['admin_id']]);
            
            if ($stmt->fetch()) {
                $error = 'Email already exists';
            } else {
                $updateStmt = $pdo->prepare("UPDATE admins SET name = ?, email = ? WHERE id = ?");
                $updateStmt->execute([$name, $email, $_SESSION['admin_id']]);
                $_SESSION['admin_name'] = $name;
                $_SESSION['admin_email'] = $email;
                $success = 'Profile updated successfully';
            }
        }
    }
}

// Get current admin info
$admin = getAdminInfo();
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Settings - ServNow Admin</title>
    <link rel="stylesheet" href="assets/style.css">
</head>
<body>
    <?php include 'includes/header.php'; ?>
    <?php include 'includes/sidebar.php'; ?>

    <div class="main-content">
        <div class="page-header">
            <h1>Settings</h1>
            <p>Manage your account settings and preferences</p>
        </div>

        <?php if ($success): ?>
            <div class="alert alert-success"><?php echo htmlspecialchars($success); ?></div>
        <?php endif; ?>

        <?php if ($error): ?>
            <div class="alert alert-danger"><?php echo htmlspecialchars($error); ?></div>
        <?php endif; ?>

        <div class="settings-container">
            <!-- Profile Settings -->
            <div class="card">
                <div class="card-header">
                    <h2>Profile Information</h2>
                </div>
                <div class="card-body">
                    <form method="POST">
                        <input type="hidden" name="action" value="update_profile">
                        <div class="form-group">
                            <label for="name">Full Name</label>
                            <input type="text" id="name" name="name" class="form-control" 
                                   value="<?php echo htmlspecialchars($admin['name']); ?>" required>
                        </div>
                        <div class="form-group">
                            <label for="email">Email Address</label>
                            <input type="email" id="email" name="email" class="form-control" 
                                   value="<?php echo htmlspecialchars($admin['email']); ?>" required>
                        </div>
                        <div class="form-group">
                            <label for="role">Role</label>
                            <input type="text" id="role" class="form-control" 
                                   value="<?php echo htmlspecialchars($admin['role']); ?>" readonly>
                        </div>
                        <div class="form-group">
                            <label>Admin Since</label>
                            <input type="text" class="form-control" 
                                   value="<?php echo date('M d, Y', strtotime($admin['created_at'])); ?>" readonly>
                        </div>
                        <button type="submit" class="btn btn-primary">Update Profile</button>
                    </form>
                </div>
            </div>

            <!-- Password Settings -->
            <div class="card">
                <div class="card-header">
                    <h2>Change Password</h2>
                </div>
                <div class="card-body">
                    <form method="POST">
                        <input type="hidden" name="action" value="change_password">
                        <div class="form-group">
                            <label for="current_password">Current Password</label>
                            <input type="password" id="current_password" name="current_password" class="form-control" required>
                        </div>
                        <div class="form-group">
                            <label for="new_password">New Password</label>
                            <input type="password" id="new_password" name="new_password" class="form-control" required>
                        </div>
                        <div class="form-group">
                            <label for="confirm_password">Confirm New Password</label>
                            <input type="password" id="confirm_password" name="confirm_password" class="form-control" required>
                        </div>
                        <button type="submit" class="btn btn-primary">Change Password</button>
                    </form>
                </div>
            </div>

            <!-- Quick Actions -->
            <div class="card">
                <div class="card-header">
                    <h2>Quick Actions</h2>
                </div>
                <div class="card-body">
                    <div class="action-buttons">
                        <a href="users.php" class="btn btn-primary">
                            <span class="btn-icon">👥</span>
                            <span class="btn-text">Manage Users</span>
                        </a>
                        <a href="providers.php" class="btn btn-success">
                            <span class="btn-icon">🔧</span>
                            <span class="btn-text">Manage Providers</span>
                        </a>
                        <a href="requests.php" class="btn btn-info">
                            <span class="btn-icon">📋</span>
                            <span class="btn-text">View Requests</span>
                        </a>
                        <a href="ratings.php" class="btn btn-warning">
                            <span class="btn-icon">⭐</span>
                            <span class="btn-text">View Ratings</span>
                        </a>
                        <a href="categories.php" class="btn btn-secondary">
                            <span class="btn-icon">📁</span>
                            <span class="btn-text">Manage Categories</span>
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <style>
        .settings-container {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 30px;
            margin-top: 20px;
        }
        
        .card-body {
            padding: 25px;
        }
        
        .action-buttons {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 15px;
        }
        
        .action-buttons .btn {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            padding: 15px 20px;
            text-decoration: none;
            border-radius: 8px;
            font-weight: 500;
            transition: all 0.3s ease;
            text-align: center;
        }
        
        .btn-icon {
            font-size: 18px;
        }
        
        .btn-text {
            font-size: 14px;
        }
        
        .btn-secondary {
            background: #6c757d;
            color: white;
        }
        
        .btn-secondary:hover {
            background: #5a6268;
            color: white;
        }
        
        .btn-warning {
            background: #ff9800;
            color: white;
        }
        
        .btn-warning:hover {
            background: #f57c00;
            color: white;
        }
        
        /* Responsive design */
        @media (max-width: 768px) {
            .settings-container {
                grid-template-columns: 1fr;
                gap: 20px;
            }
            
            .action-buttons {
                grid-template-columns: 1fr;
            }
        }
    </style>
</body>
</html>
