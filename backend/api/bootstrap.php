<?php
// Shared setup for every API endpoint: CORS, JSON output, DB connection.
$allowed = getenv('FRONTEND_ORIGIN') ?: 'http://localhost:5173';
header('Access-Control-Allow-Origin: ' . $allowed);
header('Access-Control-Allow-Credentials: true');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');
header('Content-Type: application/json; charset=utf-8');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

// Local dev (http, same site) uses Lax. A deployed frontend on another domain needs
// SameSite=None + Secure so the login cookie is sent with API requests.
$crossSite = str_starts_with($allowed, 'https://');
session_set_cookie_params([
    'lifetime' => 0, 'path' => '/', 'httponly' => true,
    'secure' => $crossSite, 'samesite' => $crossSite ? 'None' : 'Lax',
]);
session_start();

require __DIR__ . '/../db.php';
$pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

function json_input(): array {
    $d = json_decode(file_get_contents('php://input'), true);
    return is_array($d) ? $d : [];
}

// Endpoints for signed-in users only: returns the user id or answers 401.
function require_user(): int {
    if (empty($_SESSION['user_id'])) respond(['error' => 'Sign in required'], 401);
    return (int)$_SESSION['user_id'];
}

function respond($data, int $status = 200): void {
    http_response_code($status);
    echo json_encode($data, JSON_UNESCAPED_UNICODE);
    exit;
}

// Base SELECT used by every product list: product + platform + region + cheapest offer.
function product_select(): string {
    return "SELECT p.id, p.name, p.slug, p.cover_url, p.genre, p.rating, p.release_year,
                   p.is_bestseller, p.is_featured,
                   pl.name AS platform, pl.slug AS platform_slug,
                   rg.name AS region, rg.slug AS region_slug,
                   MIN(o.price) AS price,
                   MAX(o.old_price) AS old_price,
                   COUNT(o.id) AS offers_count
            FROM products p
            JOIN platforms pl ON pl.id = p.platform_id
            JOIN regions rg ON rg.id = p.region_id
            JOIN offers o ON o.product_id = p.id";
}

function format_products(array $rows): array {
    foreach ($rows as &$r) {
        $r['id'] = (int)$r['id'];
        $r['price'] = (float)$r['price'];
        $r['old_price'] = $r['old_price'] !== null ? (float)$r['old_price'] : null;
        $r['rating'] = (float)$r['rating'];
        $r['offers_count'] = (int)$r['offers_count'];
        $r['is_bestseller'] = (bool)$r['is_bestseller'];
        $r['is_featured'] = (bool)$r['is_featured'];
        $r['discount_percent'] = ($r['old_price'] && $r['old_price'] > $r['price'])
            ? (int)round((1 - $r['price'] / $r['old_price']) * 100) : 0;
    }
    return $rows;
}
