<?php
declare(strict_types=1);
// Administrator creation is deliberately a local CLI operation, never a public API.
require dirname(__DIR__) . '/bootstrap.php';
if (PHP_SAPI !== 'cli' || count($argv) !== 2) {
    fwrite(STDERR, "Usage: php server/bin/promote.php member@example.com\n");
    exit(1);
}
$email = strtolower(trim($argv[1]));
$user = query('SELECT id FROM users WHERE email=?', [$email])->fetch();
if (!$user) { fwrite(STDERR, "Register the account in the app first.\n"); exit(1); }
query("UPDATE users SET role='admin',suspended=FALSE WHERE id=?", [$user['id']]);
echo "Administrator role assigned. Log in again to refresh the app.\n";
