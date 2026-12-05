<?php
// POST /api/checkout.php  {offer_ids: number[], card_number: string}
// Signed-in users only. Payment is simulated (test card 4242 4242 4242 4242).
// Prices and keys always come from the database, never from the browser.
require __DIR__ . '/bootstrap.php';
$uid = require_user();
$in = json_input();

$ids = array_values(array_unique(array_map('intval', $in['offer_ids'] ?? [])));
if (!$ids || count($ids) > 20) respond(['error' => 'Your cart is empty'], 422);

$card = preg_replace('/\D/', '', (string)($in['card_number'] ?? ''));
if ($card !== '4242424242424242') {
    respond(['error' => 'Payment declined. Use the test card 4242 4242 4242 4242'], 402);
}

$pdo->beginTransaction();
try {
    $pdo->prepare("INSERT INTO orders (user_id, total, status, payment_method) VALUES (?, 0, 'paid', 'test card')")
        ->execute([$uid]);
    $orderId = (int)$pdo->lastInsertId();
    $total = 0.0;

    foreach ($ids as $offerId) {
        $o = $pdo->prepare('SELECT price FROM offers WHERE id = ?');
        $o->execute([$offerId]);
        $price = $o->fetchColumn();
        if ($price === false) throw new RuntimeException('One of the offers no longer exists');

        // Lock one unsold key so two buyers can never get the same key.
        $k = $pdo->prepare('SELECT id FROM game_keys WHERE offer_id = ? AND order_item_id IS NULL LIMIT 1 FOR UPDATE');
        $k->execute([$offerId]);
        $keyId = $k->fetchColumn();
        if ($keyId === false) throw new RuntimeException('Sorry, an item in your cart just sold out');

        $pdo->prepare('INSERT INTO order_items (order_id, offer_id, unit_price) VALUES (?, ?, ?)')
            ->execute([$orderId, $offerId, $price]);
        $pdo->prepare('UPDATE game_keys SET order_item_id = ? WHERE id = ?')
            ->execute([(int)$pdo->lastInsertId(), $keyId]);
        $total += (float)$price;
    }

    $pdo->prepare('UPDATE orders SET total = ? WHERE id = ?')->execute([round($total, 2), $orderId]);
    $pdo->commit();
} catch (RuntimeException $e) {
    $pdo->rollBack();
    respond(['error' => $e->getMessage()], 409);
} catch (Throwable $e) {
    $pdo->rollBack();
    respond(['error' => 'Checkout failed, please try again'], 500);
}
respond(['order_id' => $orderId, 'total' => round($total, 2)], 201);
