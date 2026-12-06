<?php
// GET /api/product.php?slug=elden-ring  -> product details + all seller offers
require __DIR__ . '/bootstrap.php';

$slug = trim($_GET['slug'] ?? '');
if ($slug === '') respond(['error' => 'slug is required'], 400);

$stmt = $pdo->prepare(product_select() . ' WHERE p.slug = ? GROUP BY p.id, pl.id, rg.id');
$stmt->execute([$slug]);
$row = $stmt->fetch(PDO::FETCH_ASSOC);
if (!$row) respond(['error' => 'Product not found'], 404);

$product = format_products([$row])[0];
$d = $pdo->prepare('SELECT description FROM products WHERE id = ?');
$d->execute([$product['id']]);
$product['description'] = $d->fetchColumn();

// Offers from every seller, with how many keys are still in stock.
$o = $pdo->prepare(
    'SELECT o.id, o.price, o.old_price, s.id AS seller_id, s.name AS seller, s.rating AS seller_rating,
            s.sales_count, (SELECT COUNT(*) FROM game_keys k WHERE k.offer_id = o.id AND k.order_item_id IS NULL) AS stock
     FROM offers o JOIN sellers s ON s.id = o.seller_id
     WHERE o.product_id = ? ORDER BY o.price ASC'
);
$o->execute([$product['id']]);
$offers = $o->fetchAll(PDO::FETCH_ASSOC);
foreach ($offers as &$of) {
    $of['id'] = (int)$of['id'];
    $of['price'] = (float)$of['price'];
    $of['old_price'] = $of['old_price'] !== null ? (float)$of['old_price'] : null;
    $of['seller_rating'] = (float)$of['seller_rating'];
    $of['sales_count'] = (int)$of['sales_count'];
    $of['stock'] = (int)$of['stock'];
}

respond(['product' => $product, 'offers' => $offers]);
