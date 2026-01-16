<?php
require_once 'config.php';
requireLogin();

// Handle actions
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $action = $_POST['action'] ?? '';
    
    if ($action === 'add_category') {
        $name = $_POST['name'] ?? '';
        $icon = $_POST['icon'] ?? '';
        $description = $_POST['description'] ?? '';
        
        if ($name) {
            $stmt = $pdo->prepare("INSERT INTO service_categories (name, icon, description) VALUES (?, ?, ?)");
            $stmt->execute([$name, $icon, $description]);
            header('Location: categories.php?success=1');
            exit();
        }
    } elseif ($action === 'edit_category') {
        $categoryId = $_POST['category_id'] ?? 0;
        $name = $_POST['name'] ?? '';
        $icon = $_POST['icon'] ?? '';
        $description = $_POST['description'] ?? '';
        
        if ($categoryId && $name) {
            $stmt = $pdo->prepare("UPDATE service_categories SET name = ?, icon = ?, description = ? WHERE id = ?");
            $stmt->execute([$name, $icon, $description, $categoryId]);
            header('Location: categories.php?success=2');
            exit();
        }
    } elseif ($action === 'delete_category') {
        $categoryId = $_POST['category_id'] ?? 0;
        if ($categoryId) {
            // Check if category is being used by any service requests
            $checkStmt = $pdo->prepare("SELECT COUNT(*) as count FROM service_requests WHERE category = (SELECT name FROM service_categories WHERE id = ?)");
            $checkStmt->execute([$categoryId]);
            $result = $checkStmt->fetch(PDO::FETCH_ASSOC);
            
            if ($result['count'] > 0) {
                header('Location: categories.php?error=Category is being used by service requests and cannot be deleted');
                exit();
            } else {
                $stmt = $pdo->prepare("DELETE FROM service_categories WHERE id = ?");
                $stmt->execute([$categoryId]);
                header('Location: categories.php?success=3');
                exit();
            }
        }
    } elseif ($action === 'toggle_status') {
        $categoryId = $_POST['category_id'] ?? 0;
        if ($categoryId) {
            $stmt = $pdo->prepare("UPDATE service_categories SET is_active = NOT is_active WHERE id = ?");
            $stmt->execute([$categoryId]);
            header('Location: categories.php?success=1');
            exit();
        }
    }
}

// Get categories
$categories = $pdo->query("SELECT * FROM service_categories ORDER BY name ASC")->fetchAll(PDO::FETCH_ASSOC);
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Categories - ServNow Admin</title>
    <link rel="stylesheet" href="assets/style.css">
</head>
<body>
    <?php include 'includes/header.php'; ?>
    <?php include 'includes/sidebar.php'; ?>

    <div class="main-content">
        <div class="page-header">
            <h1>Service Categories</h1>
            <p>Manage service categories and types</p>
        </div>

        <?php if (isset($_GET['success'])): ?>
            <?php 
            $successMessages = [
                1 => 'Status updated successfully!',
                2 => 'Category updated successfully!',
                3 => 'Category deleted successfully!'
            ];
            ?>
            <div class="alert alert-success" id="successAlert">
                <?php echo $successMessages[$_GET['success']] ?? 'Action completed successfully!'; ?>
                <button type="button" onclick="hideAlert('successAlert')" style="float: right; background: none; border: none; font-size: 18px; cursor: pointer;">&times;</button>
            </div>
        <?php endif; ?>

        <?php if (isset($_GET['error'])): ?>
            <div class="alert alert-danger" id="errorAlert">
                <?php echo htmlspecialchars($_GET['error']); ?>
                <button type="button" onclick="hideAlert('errorAlert')" style="float: right; background: none; border: none; font-size: 18px; cursor: pointer;">&times;</button>
            </div>
        <?php endif; ?>

        <div class="card">
            <div class="card-header">
                <h2>All Categories (<?php echo count($categories); ?>)</h2>
                <button onclick="document.getElementById('addModal').style.display='block'" class="btn btn-primary">
                    Add New Category
                </button>
            </div>
            <div class="table-responsive">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Name</th>
                            <th>Icon</th>
                            <th>Description</th>
                            <th>Status</th>
                            <th>Created</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($categories as $category): ?>
                        <tr>
                            <td>#<?php echo $category['id']; ?></td>
                            <td><?php echo htmlspecialchars($category['name']); ?></td>
                            <td><?php echo htmlspecialchars($category['icon']); ?></td>
                            <td><?php echo htmlspecialchars($category['description']); ?></td>
                            <td>
                                <span class="badge <?php echo $category['is_active'] ? 'badge-completed' : 'badge-cancelled'; ?>">
                                    <?php echo $category['is_active'] ? 'Active' : 'Inactive'; ?>
                                </span>
                            </td>
                            <td><?php echo date('M d, Y', strtotime($category['created_at'])); ?></td>
                            <td class="actions">
                                <div style="display: flex; gap: 5px; flex-wrap: wrap;">
                                    <button onclick="editCategory(<?php echo $category['id']; ?>, '<?php echo htmlspecialchars($category['name']); ?>', '<?php echo htmlspecialchars($category['icon']); ?>', '<?php echo htmlspecialchars($category['description']); ?>')" 
                                            class="btn btn-sm btn-primary" title="Edit">
                                        ✏️
                                    </button>
                                    <form method="POST" style="display: inline;" onsubmit="return confirmDelete(this)">
                                        <input type="hidden" name="category_id" value="<?php echo $category['id']; ?>">
                                        <input type="hidden" name="action" value="delete_category">
                                        <button type="submit" class="btn btn-sm btn-danger" title="Delete">
                                            🗑️
                                        </button>
                                    </form>
                                    <form method="POST" style="display: inline;">
                                        <input type="hidden" name="category_id" value="<?php echo $category['id']; ?>">
                                        <input type="hidden" name="action" value="toggle_status">
                                        <button type="submit" class="btn btn-sm <?php echo $category['is_active'] ? 'btn-warning' : 'btn-success'; ?>" title="Toggle Status">
                                            <?php echo $category['is_active'] ? '⏸️' : '▶️'; ?>
                                        </button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- Add Category Modal -->
    <div id="addModal" class="modal" style="display: none;">
        <div class="modal-content">
            <div class="modal-header">
                <h3>Add New Category</h3>
                <span onclick="closeModal('addModal')" class="close">&times;</span>
            </div>
            <form method="POST" onsubmit="return submitForm(this)">
                <div class="modal-body">
                    <input type="hidden" name="action" value="add_category">
                    <div class="form-group">
                        <label for="add_name">Category Name</label>
                        <input type="text" id="add_name" name="name" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label for="add_icon">Icon (Material Icon name)</label>
                        <input type="text" id="add_icon" name="icon" class="form-control" placeholder="e.g., car_repair">
                    </div>
                    <div class="form-group">
                        <label for="add_description">Description</label>
                        <textarea id="add_description" name="description" class="form-control" rows="3"></textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" onclick="closeModal('addModal')" class="btn btn-secondary">Cancel</button>
                    <button type="submit" class="btn btn-primary">Add Category</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Edit Category Modal -->
    <div id="editModal" class="modal" style="display: none;">
        <div class="modal-content">
            <div class="modal-header">
                <h3>Edit Category</h3>
                <span onclick="closeModal('editModal')" class="close">&times;</span>
            </div>
            <form method="POST" onsubmit="return submitForm(this)">
                <div class="modal-body">
                    <input type="hidden" name="action" value="edit_category">
                    <input type="hidden" id="edit_category_id" name="category_id">
                    <div class="form-group">
                        <label for="edit_name">Category Name</label>
                        <input type="text" id="edit_name" name="name" class="form-control" required>
                    </div>
                    <div class="form-group">
                        <label for="edit_icon">Icon (Material Icon name)</label>
                        <input type="text" id="edit_icon" name="icon" class="form-control" placeholder="e.g., car_repair">
                    </div>
                    <div class="form-group">
                        <label for="edit_description">Description</label>
                        <textarea id="edit_description" name="description" class="form-control" rows="3"></textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" onclick="closeModal('editModal')" class="btn btn-secondary">Cancel</button>
                    <button type="submit" class="btn btn-primary">Update Category</button>
                </div>
            </form>
        </div>
    </div>

    <style>
        .modal {
            position: fixed;
            z-index: 1000;
            left: 0;
            top: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0,0,0,0.5);
        }
        .modal-content {
            background-color: white;
            margin: 5% auto;
            padding: 0;
            border-radius: 10px;
            width: 500px;
            max-width: 90%;
        }
        .modal-header {
            padding: 20px;
            border-bottom: 1px solid #eee;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .modal-body {
            padding: 20px;
        }
        .modal-footer {
            padding: 20px;
            border-top: 1px solid #eee;
            text-align: right;
        }
        .close {
            font-size: 28px;
            font-weight: bold;
            cursor: pointer;
            color: #aaa;
        }
        .close:hover {
            color: #000;
        }
        .btn-secondary {
            background: #6c757d;
            color: white;
        }
        .btn-secondary:hover {
            background: #5a6268;
            color: white;
        }
        
        .alert {
            position: relative;
            margin-bottom: 20px;
            border-radius: 8px;
            padding: 15px 20px;
            font-weight: 500;
        }
        
        .alert-success {
            background: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }
        
        .alert-danger {
            background: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }
        
        .alert button {
            position: absolute;
            top: 5px;
            right: 10px;
            background: none;
            border: none;
            font-size: 20px;
            cursor: pointer;
            color: inherit;
            opacity: 0.7;
        }
        
        .alert button:hover {
            opacity: 1;
        }
    </style>

    <script>
        // Auto-hide success messages after 5 seconds
        document.addEventListener('DOMContentLoaded', function() {
            const successAlert = document.getElementById('successAlert');
            if (successAlert) {
                setTimeout(function() {
                    successAlert.style.display = 'none';
                }, 5000);
            }
        });

        function hideAlert(alertId) {
            document.getElementById(alertId).style.display = 'none';
        }

        function closeModal(modalId) {
            document.getElementById(modalId).style.display = 'none';
            // Clear form data when closing modal
            if (modalId === 'addModal') {
                document.getElementById('add_name').value = '';
                document.getElementById('add_icon').value = '';
                document.getElementById('add_description').value = '';
            }
        }

        function editCategory(id, name, icon, description) {
            document.getElementById('edit_category_id').value = id;
            document.getElementById('edit_name').value = name;
            document.getElementById('edit_icon').value = icon;
            document.getElementById('edit_description').value = description;
            document.getElementById('editModal').style.display = 'block';
        }

        // Close modal when clicking outside
        window.onclick = function(event) {
            const modals = document.querySelectorAll('.modal');
            modals.forEach(modal => {
                if (event.target === modal) {
                    closeModal(modal.id);
                }
            });
        }

        // Handle form submissions
        function submitForm(form) {
            const submitBtn = form.querySelector('button[type="submit"]');
            if (submitBtn) {
                submitBtn.innerHTML = 'Processing...';
                submitBtn.disabled = true;
            }
            return true;
        }

        // Handle delete confirmation
        function confirmDelete(form) {
            if (confirm('Are you sure you want to delete this category?')) {
                const submitBtn = form.querySelector('button[type="submit"]');
                if (submitBtn) {
                    submitBtn.innerHTML = 'Deleting...';
                    submitBtn.disabled = true;
                }
                return true;
            }
            return false;
        }
    </script>
</body>
</html>
