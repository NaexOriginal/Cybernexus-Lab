<?php
$page_title = 'Client Reviews - CyberNexus Corp';
include 'includes/db.php';
include 'includes/header.php';

$success = null;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $author = $_POST['author'] ?? 'Anonymous';
    $content = $_POST['content'] ?? '';
    
    // ============================================================
    // VULNERABILIDAD INTENCIONAL: XSS Almacenado
    // No se sanitiza el HTML - se guarda crudo en la BD
    // y se renderiza sin escape al mostrarlo
    // ============================================================
    $author_safe = mysqli_real_escape_string($conn, $author);
    $content_safe = mysqli_real_escape_string($conn, $content);
    
    $insert = "INSERT INTO comments (author, content) VALUES ('$author_safe', '$content_safe')";
    mysqli_query($conn, $insert);
    
    $success = "Thanks for your review! It has been published.";
}

// Cargar todos los comentarios
$comments = mysqli_query($conn, "SELECT * FROM comments ORDER BY created_at DESC");

// Simular que un "admin" automatizado revisa los comentarios y tiene una cookie con la flag
// Cuando el estudiante haga XSS, podrá robar esta cookie
?>

<div class="dashboard">
    <div class="section-header">
        <div class="section-eyebrow">Community</div>
        <h2 class="section-title">What our clients say</h2>
        <p class="section-description">
            Real feedback from organizations we've helped secure.
        </p>
    </div>
    
    <?php if ($success): ?>
        <div class="alert alert-success"><?php echo $success; ?></div>
    <?php endif; ?>
    
    <div style="background: var(--bg-secondary); border: 1px solid var(--border-subtle); padding: 2rem; border-radius: 8px; margin-bottom: 3rem;">
        <h3 style="margin-bottom: 1.5rem;">Leave a Review</h3>
        <form method="POST" action="/comments.php">
            <div class="form-group">
                <label for="author">Your Name</label>
                <input type="text" name="author" id="author" required maxlength="50">
            </div>
            <div class="form-group">
                <label for="content">Your Review</label>
                <textarea name="content" id="content" required placeholder="Tell us about your experience..."></textarea>
            </div>
            <button type="submit" class="form-submit" style="max-width: 200px;">Publish Review →</button>
        </form>
    </div>
    
    <h3 style="margin-bottom: 1.5rem;">Recent Reviews</h3>
    
    <div class="comments-list">
        <?php while ($comment = mysqli_fetch_assoc($comments)): ?>
        <div class="comment">
            <div class="comment-header">
                <span class="comment-author"><?php echo $comment['author']; ?></span>
                <span class="comment-date"><?php echo date('M d, Y · H:i', strtotime($comment['created_at'])); ?></span>
            </div>
            <div class="comment-content">
                <?php
                // VULNERABILIDAD: el contenido se imprime sin escape
                echo $comment['content'];
                ?>
            </div>
        </div>
        <?php endwhile; ?>
    </div>
</div>

<!-- 
    DEV NOTE: Reviews are stored as-is and rendered without sanitization.
    TODO: implement HTML escaping before pushing to production.
    Session tokens are managed via PHPSESSID cookie (httponly: false in dev).
-->

<?php include 'includes/footer.php'; ?>
