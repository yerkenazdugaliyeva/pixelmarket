<?php
require __DIR__ . '/../bootstrap.php';
$rows = $pdo->query(product_select() . ' WHERE p.is_bestseller = 1 GROUP BY p.id, pl.id, rg.id ORDER BY p.rating DESC LIMIT 8')->fetchAll(PDO::FETCH_ASSOC);
respond(format_products($rows));
