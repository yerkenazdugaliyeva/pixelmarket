<?php
// GET /api/products.php?q=&platform=&region=&min_price=&max_price=&sort=&page=&limit=
// Store catalog: filters, sorting, pagination and typo-tolerant search.
require __DIR__ . '/bootstrap.php';

$q        = trim($_GET['q'] ?? '');
$platform = trim($_GET['platform'] ?? '');   // platform slug
$region   = trim($_GET['region'] ?? '');     // region slug
$min      = isset($_GET['min_price']) && $_GET['min_price'] !== '' ? (float)$_GET['min_price'] : null;
$max      = isset($_GET['max_price']) && $_GET['max_price'] !== '' ? (float)$_GET['max_price'] : null;
$sort     = $_GET['sort'] ?? 'popular';
$page     = max(1, (int)($_GET['page'] ?? 1));
$limit    = min(48, max(1, (int)($_GET['limit'] ?? 12)));

$where = [];
$params = [];

if ($platform !== '') { $where[] = 'pl.slug = ?'; $params[] = $platform; }
if ($region !== '')   { $where[] = 'rg.slug = ?'; $params[] = $region; }

// Search: substring match OR fuzzy match (typos, partial words).
if ($q !== '') {
    $ids = [];
    $needle = mb_strtolower($q);
    $all = $pdo->query('SELECT id, name FROM products')->fetchAll(PDO::FETCH_ASSOC);
    foreach ($all as $row) {
        $name = mb_strtolower($row['name']);
        if (str_contains($name, $needle)) { $ids[] = (int)$row['id']; continue; }
        $tolerance = max(1, (int)floor(mb_strlen($needle) / 4));   // allowed typos
        foreach (preg_split('/[^a-z0-9]+/i', $name, -1, PREG_SPLIT_NO_EMPTY) as $word) {
            $prefix = substr($word, 0, strlen($needle));           // handles partial names
            if (levenshtein($needle, $word) <= $tolerance
                || levenshtein($needle, $prefix) <= $tolerance) {
                $ids[] = (int)$row['id'];
                break;
            }
        }
    }
    if (!$ids) respond(['items' => [], 'total' => 0, 'page' => $page, 'pages' => 0]);
    $where[] = 'p.id IN (' . implode(',', $ids) . ')';
}

$having = [];
if ($min !== null) { $having[] = 'MIN(o.price) >= ?'; $params[] = $min; }
if ($max !== null) { $having[] = 'MIN(o.price) <= ?'; $params[] = $max; }

$orderBy = match ($sort) {
    'price_asc'  => 'price ASC',
    'price_desc' => 'price DESC',
    'name'       => 'p.name ASC',
    'rating'     => 'p.rating DESC',
    'newest'     => 'p.release_year DESC',
    default      => 'p.is_bestseller DESC, p.rating DESC',
};

$sql = product_select()
     . ($where ? ' WHERE ' . implode(' AND ', $where) : '')
     . ' GROUP BY p.id, pl.id, rg.id'
     . ($having ? ' HAVING ' . implode(' AND ', $having) : '');

$countStmt = $pdo->prepare("SELECT COUNT(*) FROM ($sql) t");
$countStmt->execute($params);
$total = (int)$countStmt->fetchColumn();

$stmt = $pdo->prepare($sql . " ORDER BY $orderBy LIMIT $limit OFFSET " . (($page - 1) * $limit));
$stmt->execute($params);

respond([
    'items' => format_products($stmt->fetchAll(PDO::FETCH_ASSOC)),
    'total' => $total,
    'page'  => $page,
    'pages' => (int)ceil($total / $limit),
]);
