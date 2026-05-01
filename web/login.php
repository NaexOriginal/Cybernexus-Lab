<?php
$page_title = 'Sign In - CyberNexus Corp';
include 'includes/db.php';
include 'includes/header.php';

$error = null;
$success = null;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $username = $_POST['username'] ?? '';
    $password = $_POST['password'] ?? '';
    
    // ============================================================
    // VULNERABILIDAD INTENCIONAL: SQL Injection
    // No se sanitizan los inputs - concatenación directa en query
    // ============================================================
    $query = "SELECT id, username, role, email FROM users 
              WHERE username = '$username' AND password = '$password'";
    
    $result = mysqli_query($conn, $query);
    
    if (!$result) {
        // Error verbose para facilitar la explotación
        $error = "Database error: " . mysqli_error($conn);
    } elseif (mysqli_num_rows($result) > 0) {
        $user = mysqli_fetch_assoc($result);
        $_SESSION['user'] = $user;
        header('Location: /dashboard.php');
        exit;
    } else {
        $error = "Invalid credentials.";
    }
}
?>

<div class="form-page">
    <div class="form-container">
        <div class="form-header">
            <h2>Welcome back</h2>
            <p>Sign in to access your CyberNexus dashboard</p>
        </div>
        
        <?php if ($error): ?>
            <div class="alert alert-error"><?php echo $error; ?></div>
        <?php endif; ?>
        
        <form method="POST" action="/login.php">
            <div class="form-group">
                <label for="username">Username</label>
                <input type="text" name="username" id="username" required autocomplete="off">
            </div>
            
            <div class="form-group">
                <label for="password">Password</label>
                <input type="password" name="password" id="password" required>
            </div>
            
            <button type="submit" class="form-submit">Sign In →</button>
        </form>
        
        <div class="form-footer">
            Need access? <a href="mailto:admin@cybernexus.local">Contact your administrator</a>
        </div>
    </div>
</div>

<?php include 'includes/footer.php'; ?>
