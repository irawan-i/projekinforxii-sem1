"""Integration checks against an isolated database, never a shared/live instance.

Run with API_TEST_URL and TEST_DB_SOCKET pointing to the disposable test server.
Uses only Python's standard library and the mariadb CLI.
"""
import json
import os
import secrets
import subprocess
import urllib.error
import urllib.request

BASE = os.environ['API_TEST_URL']
SOCKET = os.environ['TEST_DB_SOCKET']


def request(method, path, body=None, token=None, status=200):
    headers = {'Content-Type': 'application/json'}
    if token:
        headers['Authorization'] = 'Bearer ' + token
    req = urllib.request.Request(BASE + path,
        data=None if body is None else json.dumps(body).encode(),
        headers=headers, method=method)
    try:
        response = urllib.request.urlopen(req, timeout=10)
    except urllib.error.HTTPError as error:
        response = error
    result = json.loads(response.read())
    assert response.status == status, (method, path, response.status, result)
    return result


suffix = secrets.token_hex(4)
password = secrets.token_urlsafe(20)
email = f'member-{suffix}@example.test'
admin_email = f'admin-{suffix}@example.test'
request('GET', '/health')
request('GET', '/discussions', status=401)
member = request('POST', '/auth/register', {'name': 'Test Member', 'email': email, 'password': password, 'role': 'admin'})
assert member['user']['role'] == 'member'
token = member['token']
request('POST', '/auth/register', {'name': 'Duplicate', 'email': email, 'password': password}, status=409)
request('POST', '/auth/login', {'email': email, 'password': 'incorrect-password'}, status=401)
request('POST', '/auth/login', {'email': email, 'password': password})
request('GET', '/admin/users', token=token, status=403)
profile = request('PATCH', '/me', {'name': 'Updated Member', 'bio': 'I enjoy discussing evidence.', 'role': 'admin'}, token)
assert profile['role'] == 'member'
assert 'email' not in request('GET', f"/users/{member['user']['id']}", token=token)
payload = {'title': 'Should schools start later?', 'body': 'Consider student health, transport, and family schedules.', 'tags': ['school-life', 'technology', 'english', 'b-indo']}
for invalid in [[], ['english'], ['school-life'], ['school-life', 'english', 'unknown'], ['school-life', 'english', 'english'], ['school-life', 'society', 'technology', 'environment', 'club-news', 'english', 'b-indo']]:
    request('POST', '/discussions', {**payload, 'tags': invalid}, token, 400)
discussion = request('POST', '/discussions', payload, token, 201)
did = discussion['id']
request('POST', f'/discussions/{did}/replies', {'body': 'Later starts may improve sleep.', 'stance': 'For'}, token, 201)
detail = request('GET', f'/discussions/{did}', token=token)
assert {t['slug'] for t in detail['tags']} == set(payload['tags'])
request('PUT', f'/discussions/{did}/tags', {'tags': ['society', 'b-indo']}, token)
assert {t['slug'] for t in request('GET', f'/discussions/{did}', token=token)['tags']} == {'society', 'b-indo'}
rid = detail['replies'][0]['id']
assert int(detail['reply_count']) == 1
request('PATCH', f'/discussions/{did}', {'locked': True}, token, 403)
request('DELETE', f'/discussions/{did}', token=token, status=403)
request('DELETE', f'/replies/{rid}', token=token, status=403)
request('POST', '/reports', {'type': 'reply', 'id': rid, 'reason': 'Please review this example reply.'}, token, 201)
admin = request('POST', '/auth/register', {'name': 'Club Admin', 'email': admin_email, 'password': password})
request('PUT', f'/discussions/{did}/tags', {'tags': ['society', 'english']}, admin['token'], 403)
subprocess.run(['mariadb', '--socket=' + SOCKET, '-u', 'root', 'common_ground_test', '-e',
    f"UPDATE users SET role='admin' WHERE id={int(admin['user']['id'])}"], check=True)
admin_token = request('POST', '/auth/login', {'email': admin_email, 'password': password})['token']
request('PUT', f'/discussions/{did}/tags', {'tags': ['technology', 'english']}, admin_token)
request('PATCH', f'/discussions/{did}', {'locked': True, 'pinned': True}, admin_token)
request('POST', f'/discussions/{did}/replies', {'body': 'Another argument.', 'stance': 'Against'}, token, 409)
reports = request('GET', '/admin/reports', token=admin_token)
report = next(r for r in reports if int(r.get('reply_id') or 0) == int(rid))
request('DELETE', f'/replies/{rid}', token=admin_token)
request('PATCH', f"/admin/reports/{report['id']}", {}, admin_token)
request('PATCH', f"/admin/users/{member['user']['id']}", {'suspended': True}, admin_token)
request('GET', '/discussions', token=token, status=401)
request('POST', '/auth/login', {'email': email, 'password': password}, status=403)
request('PATCH', f"/admin/users/{member['user']['id']}", {'suspended': False}, admin_token)
request('PATCH', f"/admin/users/{admin['user']['id']}", {'suspended': True}, admin_token, 403)
request('DELETE', f'/discussions/{did}', token=admin_token)
request('GET', f'/discussions/{did}', token=admin_token, status=404)
request('POST', '/auth/logout', {}, admin_token)
request('GET', '/admin/users', token=admin_token, status=401)
print('PASS: registration, login, profiles, discussions, replies, reports, role enforcement, locking, deletion, suspension, logout.')
