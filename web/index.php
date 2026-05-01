<?php
$page_title = 'CyberNexus Corp - Enterprise Cybersecurity';
include 'includes/header.php';
include 'includes/db.php';
?>

<section class="hero">
    <div class="hero-tag">
        <span class="pulse"></span>
        <span>SOC OPERATIONAL · ALL SYSTEMS NOMINAL</span>
    </div>
    <h1>
        Defense at the speed of <span class="accent">code.</span>
    </h1>
    <p>
        CyberNexus delivers enterprise-grade cybersecurity through autonomous threat detection,
        offensive security testing, and 24/7 incident response — engineered for organizations
        that can't afford downtime.
    </p>
    <div class="hero-actions">
        <a href="#services" class="btn-primary">
            Explore Services →
        </a>
        <a href="/login.php" class="btn-secondary">
            Client Portal
        </a>
    </div>
    
    <div class="hero-stats">
        <div class="stat">
            <div class="stat-value" data-value="847" data-suffix="+">847+</div>
            <div class="stat-label">Threats Mitigated</div>
        </div>
        <div class="stat">
            <div class="stat-value" data-value="99" data-suffix="%">99%</div>
            <div class="stat-label">Uptime SLA</div>
        </div>
        <div class="stat">
            <div class="stat-value" data-value="240" data-suffix="s">240s</div>
            <div class="stat-label">Avg. Response Time</div>
        </div>
        <div class="stat">
            <div class="stat-value" data-value="50" data-suffix="+">50+</div>
            <div class="stat-label">Enterprise Clients</div>
        </div>
    </div>
</section>

<section id="services">
    <div class="section-container">
        <div class="section-header">
            <div class="section-eyebrow">Our Services</div>
            <h2 class="section-title">Built for the modern threat landscape.</h2>
            <p class="section-description">
                Every offering is battle-tested in real environments. No marketing fluff — just
                technical excellence backed by senior practitioners.
            </p>
        </div>
        
        <div class="services-grid">
            <?php
            $result = mysqli_query($conn, "SELECT * FROM services LIMIT 4");
            $icons = ['PT', 'SOC', 'IR', 'AUD'];
            $i = 0;
            while ($row = mysqli_fetch_assoc($result)):
            ?>
            <div class="service-card">
                <div class="service-icon"><?php echo $icons[$i++] ?? '#'; ?></div>
                <h3><?php echo htmlspecialchars($row['name']); ?></h3>
                <p><?php echo htmlspecialchars($row['description']); ?></p>
            </div>
            <?php endwhile; ?>
        </div>
    </div>
</section>

<section id="search-section">
    <div class="section-container">
        <div class="section-header">
            <div class="section-eyebrow">Service Catalog</div>
            <h2 class="section-title">Find what fits your organization.</h2>
            <p class="section-description">
                Search our service catalog by name or keyword.
            </p>
        </div>
        
        <form action="/search.php" method="GET" style="max-width: 600px;">
            <div class="form-group">
                <label for="q">Search Services</label>
                <input type="text" name="q" id="q" placeholder="e.g. penetration, audit, monitoring..." required>
            </div>
            <button type="submit" class="form-submit">Search Catalog →</button>
        </form>
    </div>
</section>

<?php include 'includes/footer.php'; ?>
