<?php
$page_title = 'Dashboard - CyberNexus Corp';
include 'includes/db.php';
include 'includes/header.php';

if (!isset($_SESSION['user'])) {
    header('Location: /login.php');
    exit;
}

$user = $_SESSION['user'];
?>

<div class="dashboard">
    <div class="dashboard-header">
        <div>
            <h1>Welcome, <?php echo htmlspecialchars($user['username']); ?></h1>
            <p style="color: var(--text-secondary); margin-top: 0.5rem;">
                Last login: <?php echo date('Y-m-d H:i:s'); ?>
            </p>
        </div>
        <div class="user-badge">
            <span><?php echo htmlspecialchars($user['email'] ?? ''); ?></span>
            <span class="role-tag"><?php echo htmlspecialchars($user['role']); ?></span>
        </div>
    </div>
    
    <?php if ($user['role'] === 'admin'): ?>
    <div class="alert alert-info" style="margin-bottom: 2rem;">
        <strong>ADMIN PANEL ACCESS</strong> — You have administrative privileges. Internal company resources are available below.
    </div>
    <?php endif; ?>
    
    <div class="services-grid">
        <div class="service-card">
            <div class="service-icon">📊</div>
            <h3>Active Engagements</h3>
            <p>You have <strong style="color: var(--accent-cyan);">3 active</strong> security engagements this quarter.</p>
        </div>
        
        <div class="service-card">
            <div class="service-icon">🔔</div>
            <h3>Recent Alerts</h3>
            <p><strong style="color: var(--accent-yellow);">12 alerts</strong> require your attention.</p>
        </div>
        
        <div class="service-card">
            <div class="service-icon">📈</div>
            <h3>Security Score</h3>
            <p>Your organization's security posture: <strong style="color: var(--accent-green);">87/100</strong></p>
        </div>
    </div>
    
    <div style="margin-top: 4rem;">
        <h2 style="font-size: 1.5rem; margin-bottom: 1.5rem;">Quick Actions</h2>
        <div style="display: flex; gap: 1rem; flex-wrap: wrap;">
            <a href="/gallery.php" class="btn-secondary">Team Gallery</a>
            <a href="/comments.php" class="btn-secondary">Client Reviews</a>
            <a href="/search.php" class="btn-secondary">Service Catalog</a>
            <?php if ($user['role'] === 'admin'): ?>
            <a href="/admin.php" class="btn-primary">Admin Panel →</a>
            <?php endif; ?>
        </div>
    </div>
</div>

<?php include 'includes/footer.php'; ?>
