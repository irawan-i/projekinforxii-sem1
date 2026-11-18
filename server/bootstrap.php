<?php
declare(strict_types=1);

function db(): PDO {
    static $db;
    if ($db instanceof PDO) return $db;
    $path = getenv('COMMON_GROUND_CONFIG') ?: __DIR__ . '/config.local.php';
    if (!is_file($path)) throw new RuntimeException('Server configuration is missing.');
    $c = require $path;
    $dsn = isset($c['socket'])
        ? "mysql:unix_socket={$c['socket']};dbname={$c['database']};charset=utf8mb4"
        : "mysql:host={$c['host']};port={$c['port']};dbname={$c['database']};charset=utf8mb4";
    $db = new PDO($dsn, $c['username'], $c['password'], [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
    $db->exec("SET time_zone = '+00:00'");
    return $db;
}

function query(string $sql, array $params = []): PDOStatement {
    $s = db()->prepare($sql);
    $s->execute($params);
    return $s;
}

function respond(mixed $data, int $status = 200): never {
    http_response_code($status);
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store');
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_THROW_ON_ERROR);
    exit;
}

function fail(string $message, int $status = 400): never {
    respond(['error' => $message], $status);
}

function text(array $data, string $key, int $min, int $max): string {
    $value = $data[$key] ?? '';
    if (!is_string($value)) fail("Invalid $key.");
    $value = trim($value);
    if (mb_strlen($value) < $min || mb_strlen($value) > $max) fail("$key must contain $min–$max characters.");
    return $value;
}

function choice(array $data, string $key, array $choices): string {
    $value = $data[$key] ?? '';
    if (!in_array($value, $choices, true)) fail("Choose a valid $key.");
    return $value;
}

function validatedTags(array $data): array {
    $slugs = $data['tags'] ?? null;
    if (!is_array($slugs) || !array_is_list($slugs) || count($slugs) > 6 || count($slugs) < 2) fail('Choose at least one topic and one language, up to six tags.');
    foreach ($slugs as $slug) if (!is_string($slug)) fail('Invalid tag.');
    if (count(array_unique($slugs)) !== count($slugs)) fail('Duplicate tags are not allowed.');
    $rows = query('SELECT id,slug,kind FROM tags WHERE slug IN (' . implode(',', array_fill(0, count($slugs), '?')) . ')', $slugs)->fetchAll();
    if (count($rows) !== count($slugs) || !in_array('topic', array_column($rows, 'kind'), true) || !in_array('language', array_column($rows, 'kind'), true)) fail('Choose valid topic and language tags.');
    return $rows;
}

function attachTags(array $discussions): array {
    if (!$discussions) return [];
    $ids = array_column($discussions, 'id');
    $rows = query('SELECT dt.discussion_id,t.slug,t.kind FROM discussion_tags dt JOIN tags t ON t.id=dt.tag_id WHERE dt.discussion_id IN (' . implode(',', array_fill(0, count($ids), '?')) . ') ORDER BY t.sort_order', $ids)->fetchAll();
    $byId = [];
    foreach ($rows as $row) $byId[$row['discussion_id']][] = ['slug' => $row['slug'], 'kind' => $row['kind']];
    foreach ($discussions as &$discussion) $discussion['tags'] = $byId[$discussion['id']] ?? [];
    return $discussions;
}

function writeTags(int $id, array $tags): void {
    foreach ($tags as $tag) query('INSERT INTO discussion_tags(discussion_id,tag_id) VALUES(?,?)', [$id, $tag['id']]);
}

function publicUser(array $u, bool $own = false): array {
    $result = array_intersect_key($u, array_flip(['id', 'name', 'bio', 'role', 'created_at']));
    if ($own) $result['email'] = $u['email'];
    return $result;
}

function currentUser(bool $admin = false): array {
    $auth = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
    if (!preg_match('/^Bearer ([a-f0-9]{64})$/', $auth, $matches)) fail('Please log in to continue.', 401);
    $u = query('SELECT u.* FROM sessions s JOIN users u ON u.id=s.user_id WHERE s.token_hash=? AND s.expires_at>UTC_TIMESTAMP()', [hash('sha256', $matches[1])])->fetch();
    if (!$u) fail('Your session expired. Please log in again.', 401);
    if ($u['suspended']) fail('Your account is suspended. Contact the club administrator.', 403);
    if ($admin && $u['role'] !== 'admin') fail('Administrator access is required.', 403);
    return $u;
}

function startSession(array $u): never {
    $token = bin2hex(random_bytes(32));
    query('DELETE FROM sessions WHERE expires_at <= UTC_TIMESTAMP()');
    query('INSERT INTO sessions(token_hash,user_id,expires_at) VALUES(?,?,DATE_ADD(UTC_TIMESTAMP(), INTERVAL 7 DAY))', [hash('sha256', $token), $u['id']]);
    respond(['token' => $token, 'user' => publicUser($u, true)]);
}
