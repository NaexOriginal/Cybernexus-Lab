<?php
$page_title = 'Team Gallery - CyberNexus Corp';
include 'includes/header.php';

$gallery_dir = __DIR__ . '/assets/images/gallery';
$images = [];

if (is_dir($gallery_dir)) {
    foreach (scandir($gallery_dir) as $file) {
        if (preg_match('/\.(jpg|jpeg|png)$/i', $file)) {
            $images[] = $file;
        }
    }
}

$descriptions = [
    'team_retreat.jpg' => ['title' => 'Annual Team Retreat', 'desc' => 'Our DevOps & Security team during the 2024 retreat'],
    'office_view.jpg' => ['title' => 'HQ Office View', 'desc' => 'View from our headquarters'],
    'server_room.jpg' => ['title' => 'Datacenter Tour', 'desc' => 'Behind the scenes at our SOC'],
    'conference.jpg' => ['title' => 'CyberCon 2024', 'desc' => 'Our team presenting at the annual conference'],
    'hackathon.jpg' => ['title' => 'Internal Hackathon', 'desc' => 'Team building through capture-the-flag'],
];
?>

<div class="dashboard">
    <div class="section-header">
        <div class="section-eyebrow">Behind the Scenes</div>
        <h2 class="section-title">Our team in action</h2>
        <p class="section-description">
            A glimpse into the people and places that make CyberNexus what it is.
            All images are available for download under our internal media policy.
        </p>
    </div>
    
    <div class="gallery-grid">
        <?php foreach ($images as $img): 
            $info = $descriptions[$img] ?? ['title' => $img, 'desc' => 'Internal media'];
        ?>
        <div class="gallery-item">
            <img src="/assets/images/gallery/<?php echo htmlspecialchars($img); ?>" alt="<?php echo htmlspecialchars($info['title']); ?>" loading="lazy">
            <div class="gallery-info">
                <h4><?php echo htmlspecialchars($info['title']); ?></h4>
                <p><?php echo htmlspecialchars($info['desc']); ?></p>
                <a href="/assets/images/gallery/<?php echo htmlspecialchars($img); ?>" download class="gallery-download">
                    Download original →
                </a>
            </div>
        </div>
        <?php endforeach; ?>
    </div>
</div>

<?php include 'includes/footer.php'; ?>
