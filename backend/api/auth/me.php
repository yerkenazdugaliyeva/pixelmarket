<?php
require __DIR__ . '/../bootstrap.php';
if (empty($_SESSION['user_id'])) respond(['user' => null]);
$s = $pdo->prepare('SELECT id, name, email FROM users WHERE id = ?');
$s->execute([$_SESSION['user_id']]);
$u = $s->fetch(PDO::FETCH_ASSOC);
respond(['user' => $u ? ['id' => (int)$u['id'], 'name' => $u['name'], 'email' => $u['email']] : null]);
