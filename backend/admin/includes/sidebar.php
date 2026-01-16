<aside class="sidebar">
    <nav class="sidebar-nav">
        <a href="index.php" class="nav-item <?php echo basename($_SERVER['PHP_SELF']) == 'index.php' ? 'active' : ''; ?>">
            <span class="nav-icon">📊</span>
            <span class="nav-text">Dashboard</span>
        </a>
        <a href="users.php" class="nav-item <?php echo basename($_SERVER['PHP_SELF']) == 'users.php' ? 'active' : ''; ?>">
            <span class="nav-icon">👥</span>
            <span class="nav-text">Customers</span>
        </a>
        <a href="approval.php" class="nav-item <?php echo basename($_SERVER['PHP_SELF']) == 'approval.php' ? 'active' : ''; ?>">
            <span class="nav-icon">✅</span>
            <span class="nav-text">Service Approval</span>
            <?php
            // Show badge with pending count
            if (isset($pdo)) {
                try {
                    $pendingCount = $pdo->query("SELECT COUNT(*) FROM service_providers WHERE is_verified = 0")->fetchColumn();
                    if ($pendingCount > 0 && basename($_SERVER['PHP_SELF']) != 'approval.php'):
                    ?>
                        <span style="background: #f44336; color: white; border-radius: 10px; padding: 2px 6px; font-size: 11px; margin-left: 5px;">
                            <?php echo $pendingCount; ?>
                        </span>
                    <?php
                    endif;
                } catch (Exception $e) {
                    // Silently fail if DB not available
                }
            }
            ?>
        </a>
        <a href="providers.php" class="nav-item <?php echo basename($_SERVER['PHP_SELF']) == 'providers.php' ? 'active' : ''; ?>">
            <span class="nav-icon">🔧</span>
            <span class="nav-text">Service Providers</span>
        </a>
        <a href="requests.php" class="nav-item <?php echo basename($_SERVER['PHP_SELF']) == 'requests.php' ? 'active' : ''; ?>">
            <span class="nav-icon">📋</span>
            <span class="nav-text">Service Requests</span>
        </a>
        <a href="categories.php" class="nav-item <?php echo basename($_SERVER['PHP_SELF']) == 'categories.php' ? 'active' : ''; ?>">
            <span class="nav-icon">📁</span>
            <span class="nav-text">Categories</span>
        </a>
        <a href="ratings.php" class="nav-item <?php echo basename($_SERVER['PHP_SELF']) == 'ratings.php' ? 'active' : ''; ?>">
            <span class="nav-icon">⭐</span>
            <span class="nav-text">Ratings & Reviews</span>
        </a>
        <a href="reports.php" class="nav-item <?php echo basename($_SERVER['PHP_SELF']) == 'reports.php' ? 'active' : ''; ?>">
            <span class="nav-icon">📊</span>
            <span class="nav-text">Reports</span>
        </a>
        <a href="settings.php" class="nav-item <?php echo basename($_SERVER['PHP_SELF']) == 'settings.php' ? 'active' : ''; ?>">
            <span class="nav-icon">⚙️</span>
            <span class="nav-text">Settings</span>
        </a>
    </nav>
</aside>

