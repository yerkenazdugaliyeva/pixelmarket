<?php
require __DIR__ . '/../bootstrap.php';
respond($pdo->query('SELECT id, title, subtitle, image_url, link_url FROM banners WHERE is_active = 1 ORDER BY sort_order')->fetchAll(PDO::FETCH_ASSOC));
