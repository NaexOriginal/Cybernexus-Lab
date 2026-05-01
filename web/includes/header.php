<?php
// =============================================================================
// Session initialization
// =============================================================================
// VULNERABILIDAD INTENCIONAL: el ID de sesión incluye un "token interno"
// al inicio que en realidad contiene FLAG_2. Si un atacante consigue
// robar el PHPSESSID vía XSS (document.cookie), obtiene la flag.
//
// PHPSESSID solo acepta caracteres alfanuméricos, comas y guiones.
// Por eso sustituimos las llaves de la flag por caracteres válidos.
// =============================================================================

if (session_status() === PHP_SESSION_NONE) {
    // Forzamos un session_id que empiece con la FLAG_2
    // PHP solo permite [a-zA-Z0-9,-] en session IDs
    if (!isset($_COOKIE['PHPSESSID']) || !preg_match('/^FLAG_2/', $_COOKIE['PHPSESSID'])) {
        $flag_prefix = 'FLAG_2-st0r3d_xss_st34ls_s3ss10n_t0k3ns-';
        $random_part = bin2hex(random_bytes(12));
        session_id($flag_prefix . $random_part);
    }
    session_start();
}

$page_title = $page_title ?? 'CyberNexus Corp';
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="generator" content="CyberNexus-Framework/2.4.1">
    <title><?php echo htmlspecialchars($page_title); ?></title>
    <link rel="stylesheet" href="/assets/css/style.css">
    <link rel="icon" type="image/svg+xml" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'><rect width='32' height='32' rx='6' fill='%2300e5ff'/><text x='16' y='22' font-family='monospace' font-size='18' font-weight='bold' text-anchor='middle' fill='%230a0e14'>C</text></svg>">
</head>
<body>
    <nav class="navbar">
        <div class="nav-container">
            <a href="/index.php" class="logo">
                <div class="logo-mark">C</div>
                <span>CyberNexus</span>
            </a>
            <ul class="nav-links">
                <li><a href="/index.php">Home</a></li>
                <li><a href="/index.php#services">Services</a></li>
                <li><a href="/comments.php">Reviews</a></li>
                <li><a href="/gallery.php">Gallery</a></li>
                <?php if (isset($_SESSION['user'])): ?>
                    <li><a href="/dashboard.php">Dashboard</a></li>
                    <li><a href="/logout.php" class="btn-login">Logout →</a></li>
                <?php else: ?>
                    <li><a href="/login.php" class="btn-login">Sign In →</a></li>
                <?php endif; ?>
            </ul>
        </div>
    </nav>
