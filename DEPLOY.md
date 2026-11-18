# Deploying KEBAB

The app talks only to the PHP API. MySQL stays on the server and is never exposed
to phones or laptops. This guide targets a single Ubuntu 22.04/24.04 VPS with
nginx, PHP-FPM, MariaDB, and a TLS certificate.

Artifacts are produced by `tool/package_release.sh`; this document covers the
server they talk to.

## 1. Server packages

```sh
sudo apt update
sudo apt install -y nginx mariadb-server php-fpm php-mysql php-mbstring certbot python3-certbot-nginx
```

Check which PHP-FPM socket your release provides and note its version:

```sh
ls /run/php/
```

## 2. Database

```sh
sudo mariadb
```

```sql
CREATE DATABASE common_ground CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'common_ground'@'127.0.0.1' IDENTIFIED BY 'A-LONG-RANDOM-PASSWORD';
GRANT SELECT, INSERT, UPDATE, DELETE ON common_ground.* TO 'common_ground'@'127.0.0.1';
FLUSH PRIVILEGES;
```

Import the current schema. It already contains the tag tables, so do **not** also
run `server/migrations/001_discussion_tags.sql` on a fresh install — that file
exists only to upgrade a database created before tags shipped.

```sh
mariadb -u common_ground -p common_ground < server/schema.sql
```

Keep MariaDB on its default `bind-address = 127.0.0.1`; it must not be reachable
from the internet.

## 3. Application files

```sh
sudo mkdir -p /var/www/kebab
sudo rsync -a --delete \
  --exclude 'config.local.php' --exclude 'tests' \
  ./server/ /var/www/kebab/server/
sudo chown -R www-data:www-data /var/www/kebab
sudo chmod -R o-rwx /var/www/kebab
```

Create `/var/www/kebab/server/config.local.php` from `config.example.php`, with
the database credentials from step 2:

```php
<?php
return [
    'host' => '127.0.0.1',
    'port' => 3306,
    'database' => 'common_ground',
    'username' => 'common_ground',
    'password' => 'A-LONG-RANDOM-PASSWORD',
];
```

```sh
sudo chmod 640 /var/www/kebab/server/config.local.php
sudo chown www-data:www-data /var/www/kebab/server/config.local.php
```

The web root is `server/public` only. `bootstrap.php`, `bin/`, `migrations/`, and
`schema.sql` must never be served directly.

## 4. nginx

`/etc/nginx/sites-available/kebab`:

```nginx
server {
    listen 80;
    server_name forum.example.sch.id;

    root /var/www/kebab/server/public;
    index index.php;

    client_max_body_size 1m;

    location / {
        try_files $uri /index.php?$query_string;
    }

    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php8.3-fpm.sock;  # match `ls /run/php/`
    }

    location ~ /\. {
        deny all;
    }
}
```

```sh
sudo ln -s /etc/nginx/sites-available/kebab /etc/nginx/sites-enabled/kebab
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t && sudo systemctl reload nginx
```

## 5. HTTPS

The release app refuses plain HTTP, so TLS is not optional.

```sh
sudo certbot --nginx -d forum.example.sch.id
sudo systemctl enable --now certbot.timer
```

Verify from outside the server:

```sh
curl https://forum.example.sch.id/health
# {"status":"ok"}
```

## 6. PHP hardening

In `/etc/php/*/fpm/php.ini`:

```ini
expose_php = Off
display_errors = Off
log_errors = On
```

```sh
sudo systemctl restart php8.3-fpm   # match your version
```

Optional but recommended, add to the nginx `server` block after certbot runs:

```nginx
add_header Strict-Transport-Security "max-age=31536000" always;
```

Application-level throttling for login already exists in PHP. If you want a
coarse per-IP limit as well:

```nginx
limit_req_zone $binary_remote_addr zone=api:10m rate=10r/s;
# inside server { }:
limit_req zone=api burst=20 nodelay;
```

## 7. First administrator

Public registration can never grant administrator rights.

```sh
sudo -u www-data php /var/www/kebab/server/bin/promote.php you@example.com
```

The member must log out and back in for **Moderation** to appear.

## 8. Backups

```sh
sudo install -d -m 700 /var/backups/kebab
sudo mysqldump --single-transaction --routines common_ground \
  | gzip > /var/backups/kebab/common_ground-$(date +%F).sql.gz
```

Put that in `/etc/cron.d/kebab-backup` as a nightly job and copy the files off the
server. Test a restore before you need one.

## 9. Updating a deployment

1. Back up the database.
2. Copy the new `server/` tree, keeping `config.local.php`.
3. Run `find /var/www/kebab -name '*.php' -exec php -l {} \;` and check `/health`.
4. If a release ships a migration, apply it once and keep the old schema column
   until the release no longer reads it.
5. Publish the matching app build; old app versions keep working as long as the
   API stays backward compatible.

## 10. Known limits

- No password reset. Recover an account by resetting `password_hash` in the
  database with a freshly generated hash, or have the member re-register.
- Session tokens live seven days and are invalidated on suspension or logout.
- API error messages are English; the interface itself is English or Indonesian.
- Discussion content is never translated.
- No account-deletion flow. If the app is ever listed on Google Play, that policy
  requirement must be implemented first.

## Troubleshooting

| Symptom in the app | Check |
| --- | --- |
| "Cannot reach the club server" | `systemctl status nginx php8.3-fpm`, then `curl /health` |
| Health check returns 500 | `config.local.php` credentials, `SELECT 1` as the DB user |
| Login fails for every account | database user grants, clock skew, `sessions` table |
| Discussions list empty but login works | `tags` and `discussion_tags` rows were imported with the schema |
| TLS warning on the device | certificate chain and domain name; never bypass it |
