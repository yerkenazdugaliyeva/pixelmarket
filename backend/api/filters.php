<?php
// GET /api/filters.php -> options for the store filter sidebar
require __DIR__ . '/bootstrap.php';

$range = $pdo->query('SELECT MIN(price) AS min, MAX(price) AS max FROM offers')->fetch(PDO::FETCH_ASSOC);
respond([
    'platforms' => $pdo->query('SELECT name, slug FROM platforms ORDER BY name')->fetchAll(PDO::FETCH_ASSOC),
    'regions'   => $pdo->query('SELECT name, slug FROM regions ORDER BY name')->fetchAll(PDO::FETCH_ASSOC),
    'price'     => ['min' => (float)$range['min'], 'max' => (float)$range['max']],
    'sorts'     => [
        ['value' => 'popular',    'label' => 'Popular'],
        ['value' => 'price_asc',  'label' => 'Price: low to high'],
        ['value' => 'price_desc', 'label' => 'Price: high to low'],
        ['value' => 'rating',     'label' => 'Rating'],
        ['value' => 'newest',     'label' => 'Newest'],
        ['value' => 'name',       'label' => 'Name A-Z'],
    ],
]);
