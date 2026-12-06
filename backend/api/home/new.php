<?php
require __DIR__ . '/../bootstrap.php';
$rows = $pdo->query(product_select() . ' GROUP BY p.id, pl.id, rg.id ORDER BY p.release_year DESC, p.id DESC LIMIT 8')->fetchAll(PDO::FETCH_ASSOC);
respond(format_products($rows));
