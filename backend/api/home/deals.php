<?php
require __DIR__ . '/../bootstrap.php';
$rows = $pdo->query(product_select() . ' WHERE o.old_price IS NOT NULL GROUP BY p.id, pl.id, rg.id
    ORDER BY (1 - MIN(o.price) / MAX(o.old_price)) DESC LIMIT 8')->fetchAll(PDO::FETCH_ASSOC);
respond(format_products($rows));
