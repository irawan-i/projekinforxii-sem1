<?php
declare(strict_types=1);
require dirname(__DIR__) . '/bootstrap.php';

try {
    $method = $_SERVER['REQUEST_METHOD'];
    $path = rtrim(parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH), '/') ?: '/';
    $raw = file_get_contents('php://input', false, null, 0, 65537);
    if (strlen($raw) > 65536) fail('Request is too large.', 413);
    $data = $raw === '' ? [] : json_decode($raw, true, 16, JSON_THROW_ON_ERROR);
    if (!is_array($data)) fail('Expected a JSON object.');

    if ($path === '/health' && $method === 'GET') {
        query('SELECT 1');
        respond(['status' => 'ok']);
    }
    if (in_array($path, ['/auth/register', '/auth/login'], true) && $method === 'POST') {
        $email = strtolower(text($data, 'email', 3, 190));
        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) fail('Enter a valid email address.');
        $password = $data['password'] ?? '';
        if (!is_string($password) || strlen($password) < 8 || strlen($password) > 72) fail('Use a password with 8–72 bytes.');
        $fingerprint = hash('sha256', ($_SERVER['REMOTE_ADDR'] ?? '') . '|' . $email);
        query('DELETE FROM login_attempts WHERE window_start < DATE_SUB(UTC_TIMESTAMP(), INTERVAL 15 MINUTE)');
        $attempt = query('SELECT attempts FROM login_attempts WHERE fingerprint=?', [$fingerprint])->fetch();
        if ($attempt && $attempt['attempts'] >= 15) fail('Too many attempts. Try again in 15 minutes.', 429);
        query('INSERT INTO login_attempts(fingerprint,window_start) VALUES(?,UTC_TIMESTAMP()) ON DUPLICATE KEY UPDATE attempts=attempts+1', [$fingerprint]);
        if ($path === '/auth/register') {
            $name = text($data, 'name', 2, 60);
            try {
                query('INSERT INTO users(name,email,password_hash) VALUES(?,?,?)', [$name, $email, password_hash($password, PASSWORD_DEFAULT)]);
            } catch (PDOException $e) {
                if ($e->getCode() === '23000') fail('An account already uses this email.', 409);
                throw $e;
            }
        }
        $u = query('SELECT * FROM users WHERE email=?', [$email])->fetch();
        if (!$u || !password_verify($password, $u['password_hash'])) fail('Email or password is incorrect.', 401);
        if ($u['suspended']) fail('Your account is suspended. Contact the club administrator.', 403);
        query('DELETE FROM login_attempts WHERE fingerprint=?', [$fingerprint]);
        startSession($u);
    }

    $u = currentUser(str_starts_with($path, '/admin'));
    if ($path === '/auth/logout' && $method === 'POST') {
        query('DELETE FROM sessions WHERE token_hash=?', [hash('sha256', substr($_SERVER['HTTP_AUTHORIZATION'], 7))]);
        respond(['ok' => true]);
    }
    if ($path === '/me') {
        if ($method === 'PATCH') {
            query('UPDATE users SET name=?,bio=? WHERE id=?', [text($data, 'name', 2, 60), text($data, 'bio', 0, 500), $u['id']]);
            $u = query('SELECT * FROM users WHERE id=?', [$u['id']])->fetch();
        } elseif ($method !== 'GET') fail('Method not allowed.', 405);
        respond(publicUser($u, true));
    }
    if (preg_match('#^/users/(\d+)$#', $path, $m) && $method === 'GET') {
        $profile = query('SELECT * FROM users WHERE id=?', [$m[1]])->fetch();
        if (!$profile) fail('Profile not found.', 404);
        respond(publicUser($profile));
    }
    $select = 'SELECT d.*,u.name AS author_name,(SELECT COUNT(*) FROM replies r WHERE r.discussion_id=d.id) AS reply_count FROM discussions d JOIN users u ON u.id=d.author_id';
    if ($path === '/discussions') {
        if ($method === 'GET') respond(attachTags(query($select . ' ORDER BY pinned DESC,created_at DESC,id DESC LIMIT 200')->fetchAll()));
        if ($method === 'POST') {
            $tags = validatedTags($data);
            $title = text($data, 'title', 8, 180); $body = text($data, 'body', 20, 10000);
            $legacy = ['school-life'=>'School life','society'=>'Society','technology'=>'Technology','environment'=>'Environment','club-news'=>'Club news'];
            $category = null; foreach ($tags as $tag) if ($tag['kind'] === 'topic') { $category = $legacy[$tag['slug']]; break; }
            db()->beginTransaction();
            query('INSERT INTO discussions(author_id,title,body,category) VALUES(?,?,?,?)', [$u['id'], $title, $body, $category]);
            $id = (int)db()->lastInsertId(); writeTags($id, $tags); db()->commit();
            respond(['id' => $id], 201);
        }
    }
    if (preg_match('#^/discussions/(\d+)/tags$#', $path, $tagMatch) && $method === 'PUT') {
        $id = (int)$tagMatch[1];
        $owner = query('SELECT author_id FROM discussions WHERE id=?', [$id])->fetchColumn();
        if ($owner === false) fail('This discussion no longer exists.', 404);
        if ((int)$owner !== (int)$u['id'] && $u['role'] !== 'admin') fail('Only the author or an administrator can edit tags.', 403);
        $tags = validatedTags($data);
        db()->beginTransaction(); query('DELETE FROM discussion_tags WHERE discussion_id=?', [$id]); writeTags($id, $tags); db()->commit();
        respond(['ok'=>true]);
    }
    if (preg_match('#^/discussions/(\d+)(/replies)?$#', $path, $m)) {
        $id = (int)$m[1];
        $d = query($select . ' WHERE d.id=?', [$id])->fetch();
        if (!$d) fail('This discussion no longer exists.', 404);
        if (isset($m[2]) && $method === 'POST') {
            $body = text($data, 'body', 2, 5000);
            $stance = choice($data, 'stance', ['For', 'Against', 'Exploring']);
            db()->beginTransaction();
            $locked = query('SELECT locked FROM discussions WHERE id=? FOR UPDATE', [$id])->fetchColumn();
            if ($locked === false || $locked) { db()->rollBack(); fail('This discussion is closed for replies.', 409); }
            query('INSERT INTO replies(discussion_id,author_id,body,stance) VALUES(?,?,?,?)', [$id, $u['id'], $body, $stance]);
            db()->commit();
            respond(['ok' => true], 201);
        }
        if (!isset($m[2]) && $method === 'GET') {
            $d = attachTags([$d])[0];
            $d['replies'] = query('SELECT r.*,u.name AS author_name FROM replies r JOIN users u ON u.id=r.author_id WHERE discussion_id=? ORDER BY created_at,id', [$id])->fetchAll();
            respond($d);
        }
        if (!isset($m[2]) && $method === 'DELETE') {
            currentUser(true);
            query('DELETE FROM discussions WHERE id=?', [$id]);
            respond(['ok' => true]);
        }
        if (!isset($m[2]) && $method === 'PATCH') {
            currentUser(true);
            foreach (['locked', 'pinned'] as $field) {
                if (isset($data[$field])) {
                    if (!is_bool($data[$field])) fail("Invalid $field.");
                    query("UPDATE discussions SET $field=? WHERE id=?", [(int)$data[$field], $id]);
                }
            }
            respond(['ok' => true]);
        }
    }
    if (preg_match('#^/replies/(\d+)$#', $path, $m) && $method === 'DELETE') {
        currentUser(true);
        query('DELETE FROM replies WHERE id=?', [$m[1]]);
        respond(['ok' => true]);
    }
    if ($path === '/reports' && $method === 'POST') {
        $type = choice($data, 'type', ['discussion', 'reply']);
        $id = filter_var($data['id'] ?? null, FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]);
        if (!$id) fail('Invalid content id.');
        $table = $type === 'discussion' ? 'discussions' : 'replies';
        if (!query("SELECT id FROM $table WHERE id=?", [$id])->fetch()) fail('Content no longer exists.', 404);
        query('INSERT INTO reports(reporter_id,discussion_id,reply_id,reason) VALUES(?,?,?,?)', [$u['id'], $type === 'discussion' ? $id : null, $type === 'reply' ? $id : null, text($data, 'reason', 5, 500)]);
        respond(['ok' => true], 201);
    }
    if ($path === '/admin/reports' && $method === 'GET') {
        respond(query('SELECT r.*,u.name AS reporter_name,d.title AS discussion_title,p.body AS reply_body,p.discussion_id AS reply_discussion_id FROM reports r JOIN users u ON u.id=r.reporter_id LEFT JOIN discussions d ON d.id=r.discussion_id LEFT JOIN replies p ON p.id=r.reply_id WHERE r.resolved=FALSE ORDER BY r.created_at')->fetchAll());
    }
    if (preg_match('#^/admin/reports/(\d+)$#', $path, $m) && $method === 'PATCH') {
        query('UPDATE reports SET resolved=TRUE WHERE id=?', [$m[1]]);
        respond(['ok' => true]);
    }
    if ($path === '/admin/users' && $method === 'GET') {
        respond(query('SELECT id,name,role,suspended,created_at FROM users ORDER BY name')->fetchAll());
    }
    if (preg_match('#^/admin/users/(\d+)$#', $path, $m) && $method === 'PATCH') {
        if (!isset($data['suspended']) || !is_bool($data['suspended'])) fail('Invalid suspension status.');
        $target = query('SELECT role FROM users WHERE id=?', [$m[1]])->fetch();
        if (!$target) fail('Member not found.', 404);
        if ($target['role'] === 'admin') fail('Administrator accounts cannot be suspended here.', 403);
        query('UPDATE users SET suspended=? WHERE id=?', [(int)$data['suspended'], $m[1]]);
        if ($data['suspended']) query('DELETE FROM sessions WHERE user_id=?', [$m[1]]);
        respond(['ok' => true]);
    }
    fail('Endpoint not found.', 404);
} catch (JsonException $e) {
    fail('Invalid JSON request.', 400);
} catch (Throwable $e) {
    error_log('Common Ground server error: ' . $e->getMessage());
    fail('The server could not complete this request. Check the server configuration and try again.', 500);
}
