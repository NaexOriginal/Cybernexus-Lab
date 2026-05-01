<?php
$page_title = 'Search Services - CyberNexus Corp';
include 'includes/db.php';
include 'includes/header.php';

$query_term = $_GET['q'] ?? '';
$results = null;
$error = null;

if (!empty($query_term)) {
    // ============================================================
    // VULNERABILIDAD INTENCIONAL: SQL Injection (UNION-based)
    // Permite extraer datos de cualquier tabla, incluida 'flags'
    // ============================================================
    $query = "SELECT name, description, price FROM services 
              WHERE name LIKE '%$query_term%' OR description LIKE '%$query_term%'";
    
    $results = mysqli_query($conn, $query);
    
    if (!$results) {
        $error = "Search error: " . mysqli_error($conn);
    }
}
?>

<div class="dashboard">
    <div class="section-header">
        <div class="section-eyebrow">Service Catalog</div>
        <h2 class="section-title">Search Results</h2>
        <p class="section-description">
            Results for: <strong style="color: var(--accent-cyan); font-family: var(--font-mono);">"<?php echo htmlspecialchars($query_term); ?>"</strong>
        </p>
    </div>
    
    <form action="/search.php" method="GET" style="margin-bottom: 2rem;">
        <div class="form-group">
            <input type="text" name="q" value="<?php echo htmlspecialchars($query_term); ?>" placeholder="Refine your search..." required>
        </div>
        <button type="submit" class="form-submit" style="max-width: 200px;">Search →</button>
    </form>
    
    <?php if ($error): ?>
        <div class="alert alert-error"><?php echo $error; ?></div>
    <?php endif; ?>
    
    <?php if ($results && mysqli_num_rows($results) > 0): ?>
        <div class="search-results">
            <?php while ($row = mysqli_fetch_assoc($results)): ?>
            <div class="search-result">
                <h4><?php echo htmlspecialchars($row['name']); ?></h4>
                <p style="color: var(--text-secondary); margin: 0.5rem 0;">
                    <?php echo htmlspecialchars($row['description']); ?>
                </p>
                <div class="price">$<?php echo number_format($row['price'], 2); ?> / engagement</div>
            </div>
            <?php endwhile; ?>
        </div>
    <?php elseif (!empty($query_term) && !$error): ?>
        <div class="alert alert-info">No results found for your query.</div>
    <?php endif; ?>
</div>

<?php include 'includes/footer.php'; ?>
