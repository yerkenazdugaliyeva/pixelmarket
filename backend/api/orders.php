<?php
// GET /api/orders.php -> order history of the signed-in user, with delivered keys
require __DIR__ . '/bootstrap.php';
$uid = require_user();

$s = $pdo->prepare('SELECT id, total, status, payment_method, created_at FROM orders WHERE user_id = ? ORDER BY id DESC');
$s->execute([$uid]);
$orders = $s->fetchAll(PDO::FETCH_ASSOC);
if (!$orders) respond([]);

$ids = implode(',', array_map(fn($o) => (int)$o['id'], $orders));
$items = $pdo->query(
    "SELECT oi.order_id, oi.unit_price, p.name, p.slug, pl.name AS platform, s.name AS seller, k.key_code
     FROM order_items oi
     JOIN offers o ON o.id = oi.offer_id
     JOIN products p ON p.id = o.product_id
     JOIN platforms pl ON pl.id = p.platform_id
     JOIN sellers s ON s.id = o.seller_id
     LEFT JOIN game_keys k ON k.order_item_id = oi.id
     WHERE oi.order_id IN ($ids)"
)->fetchAll(PDO::FETCH_ASSOC);

foreach ($orders as &$o) {
    $o['id'] = (int)$o['id'];
    $o['total'] = (float)$o['total'];
    $o['items'] = [];
    foreach ($items as $it) {
        if ((int)$it['order_id'] === $o['id']) {
            $it['unit_price'] = (float)$it['unit_price'];
            unset($it['order_id']);
            $o['items'][] = $it;
        }
    }
}
respond($orders);
