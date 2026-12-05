<?php
require __DIR__ . '/../bootstrap.php';
$in = json_input();
$name = trim($in['name'] ?? '');
$email = strtolower(trim($in['email'] ?? ''));
$pass = (string)($in['password'] ?? '');

if ($name === '' || !filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($pass) < 6) {
    respond(['error' => 'Enter a name, a valid email and a password of at least 6 characters'], 422);
}
$c = $pdo->prepare('SELECT id FROM users WHERE email = ?');
$c->execute([$email]);
if ($c->fetch()) respond(['error' => 'This email is already registered'], 409);

$pdo->prepare('INSERT INTO users (name, email, password) VALUES (?, ?, ?)')
    ->execute([$name, $email, password_hash($pass, PASSWORD_DEFAULT)]);
session_regenerate_id(true);
$_SESSION['user_id'] = (int)$pdo->lastInsertId();
respond(['user' => ['id' => $_SESSION['user_id'], 'name' => $name, 'email' => $email]], 201);
