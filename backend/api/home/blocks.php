<?php
// GET /api/home/blocks.php -> homepage layout; each block names its own endpoint.
require __DIR__ . '/../bootstrap.php';
respond($pdo->query('SELECT slug, title, type, endpoint FROM home_blocks WHERE is_active = 1 ORDER BY sort_order')->fetchAll(PDO::FETCH_ASSOC));
