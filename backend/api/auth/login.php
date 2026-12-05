<?php
require __DIR__ . '/../bootstrap.php';
$in = json_input();
$email = strtolower(trim($in['email'] ?? ''));
$pass = (string)($in['password'] ?? '');

$s = $pdo->prepare('SELECT id, name, email, password FROM users WHERE email = ?');
$s->execute([$email]);
$u = $s->fetch(PDO::FETCH_ASSOC);
if (!$u || !password_verify($pass, $u['password'])) respond(['error' => 'Wrong email or password'], 401);

session_regenerate_id(true);
$_SESSION['user_id'] = (int)$u['id'];
respond(['user' => ['id' => (int)$u['id'], 'name' => $u['name'], 'email' => $u['email']]]);
