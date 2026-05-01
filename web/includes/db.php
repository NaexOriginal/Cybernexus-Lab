<?php
// =============================================================================
// Database connection
// =============================================================================
$db_host = 'localhost';
$db_user = 'webapp';
$db_pass = 'w3b4pp_p4ss_2024';
$db_name = 'cybernexus';

$conn = @mysqli_connect($db_host, $db_user, $db_pass, $db_name);

if (!$conn) {
    die('<div style="background:#1a212e;color:#ff7eb6;padding:2rem;font-family:monospace;border-radius:4px;margin:2rem;">Database connection error: ' . mysqli_connect_error() . '</div>');
}

mysqli_set_charset($conn, 'utf8');
?>
