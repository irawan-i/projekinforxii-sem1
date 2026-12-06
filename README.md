# KEBAB

[Bahasa Indonesia](#bahasa-indonesia) | [English](#english)

## Bahasa Indonesia

KEBAB adalah forum klub debat untuk proyek sekolah, dibuat dengan **Flutter → API JSON PHP → MySQL**. Aplikasi mendukung Android, iOS, dan Linux melalui satu basis kode. Flutter berkomunikasi dengan API PHP; aplikasi tidak terhubung langsung ke MySQL.

### Fitur

- Pendaftaran dan masuk dengan akun pribadi, profil, nama tampilan, dan biografi.
- Diskusi, pencarian, penyaringan, serta balasan dengan sikap mendukung, menentang, atau menjelajahi topik.
- Beberapa tag topik dan bahasa pada setiap diskusi, termasuk **English** dan **B.Indo**. Filter topik dan bahasa dapat digabungkan.
- Laporan dan moderasi oleh administrator: menyematkan, menutup, atau menghapus diskusi; meninjau laporan; dan menangguhkan anggota.
- Bahasa antarmuka Inggris dan Indonesia yang tersimpan di perangkat. Isi diskusi tetap dalam bahasa aslinya.
- Tampilan responsif serta pilihan tema terang, gelap, atau mengikuti sistem.

### Menjalankan pratinjau

Siapkan Flutter 3.44.8 / Dart 3.12.2 atau versi baru yang kompatibel, lalu jalankan dari direktori proyek:

```sh
flutter pub get
flutter run -d linux --dart-define=PREVIEW=true
```

Pratinjau menggunakan data contoh di memori dan menampilkan penanda pratinjau; perubahan akan hilang saat aplikasi dimulai ulang. Untuk memakai API dan MySQL, jalankan tanpa `PREVIEW=true`. Aplikasi tidak otomatis beralih ke data contoh ketika koneksi gagal.

### Menyiapkan server lokal

1. Pasang MySQL 8+ atau MariaDB, serta PHP 8.2+ dengan ekstensi `pdo_mysql` dan `mbstring`.
2. Buat basis data dan pengguna MySQL khusus. Impor `server/schema.sql` ke **basis data baru yang kosong**.
3. Salin `server/config.example.php` menjadi `server/config.local.php`, lalu isi host, port, nama basis data, nama pengguna, dan kata sandi. Berkas konfigurasi lokal tidak masuk Git; jangan bagikan isinya.
4. Dari direktori proyek, jalankan server dan biarkan terminalnya terbuka:

   ```sh
   php -S 127.0.0.1:8080 -t server/public server/public/index.php
   ```

5. Buka `http://127.0.0.1:8080/health` untuk memeriksa koneksi API dan basis data. Di terminal lain, jalankan `flutter run -d linux`.
6. Daftarkan akun administrator sebagai anggota biasa, lalu jalankan `php server/bin/promote.php email-anda@example.com`. Keluar dan masuk kembali untuk menampilkan menu moderasi.

Langkah SQL lengkap, petunjuk migrasi untuk basis data lama, serta konfigurasi perangkat Android/iOS tersedia pada bagian **English** di bawah. Untuk hosting Virtualmin dan HTTPS, lihat `DEPLOY.md`. Cadangkan basis data sebelum migrasi; jangan mengimpor skema baru ke basis data yang sudah berisi data.
**Gunakan file kebab.sql jika ingin mengikuti template**

### Membuat dan memeriksa rilis

Rilis Android memerlukan kunci penandatanganan dan alamat API HTTPS. Setelah menyiapkan `android/key.properties` sesuai petunjuk [Build a release](#build-a-release-android--linux), buat APK dan paket Linux dengan:

```sh
bash tool/package_release.sh https://domain-anda.example
```

Ganti alamat tersebut dengan alamat API sebenarnya. Skrip tidak menimpa direktori rilis yang sudah ada. Simpan cadangan keystore dan kata sandinya secara terpisah; jangan masukkan ke Git atau paket yang dibagikan. Pembuatan dan pengujian iOS memerlukan macOS dan Xcode.

Untuk pemeriksaan proyek:

```sh
flutter analyze
flutter test
find server -name '*.php' -exec php -l {} \;
```

Pengujian integrasi server harus menggunakan basis data pengujian **terpisah**, bukan data klub. Lihat bagian [Verify](#verify) untuk perintah dan persyaratannya.

### Batasan

Pilihan bahasa tersimpan setelah aplikasi dimulai ulang, tetapi sesi masuk dan pilihan tema saat ini hanya disimpan di memori. Pesan kesalahan dari server dapat tetap berbahasa Inggris. Belum tersedia reset kata sandi, verifikasi email, lampiran, notifikasi, atau paginasi.

---

## English

A high-school debate club forum built with **Flutter → PHP JSON API → localhost MySQL**. Android, iOS, and Linux share one Dart codebase.

## Features

- Individual registration/login, display names, biographies, and member profiles.
- Discussions with search, topic filters, author filtering, and For / Against / Exploring replies.
- Reports and administrator tools: pin, close/reopen, remove discussions/replies, review reports, and suspend/restore members.
- Responsive navigation, light/dark/system appearance, and centralized styling.
- English and Bahasa Indonesia interface language, remembered on this device. Discussion content stays in its original language.
- Multiple topic and language tags per discussion, including both **English** and **B.Indo**; combine topic and language filters.

## Run the visual preview

Requires Flutter 3.44.8 / Dart 3.12.2 or a compatible newer SDK. On this machine:

```sh
export PATH="$HOME/development/flutter_linux_3.44.8-stable/flutter/bin:$PATH"
cd ~/Projects/common_ground
flutter pub get
flutter run -d linux --dart-define=PREVIEW=true
```

Preview starts as a sample administrator and displays a preview banner. Its edits and moderation actions exist only in memory and reset on restart. Preview login is simulated; registration needs the real server. **Omit `PREVIEW=true` to use MySQL mode**, which is the default. A failed connection never silently switches to sample data.

## Set up localhost MySQL

Install MySQL 8+ or MariaDB, PHP 8.2+ with `pdo_mysql` and `mbstring`, and the platform's Flutter build prerequisites. MySQL stays on the computer running PHP; Flutter connects only to PHP.

### 1. Create the database

Open your MySQL administrator console (`mysql -u root -p`, or your installation's socket-authenticated equivalent). Run once, replacing the password placeholder:

```sql
CREATE DATABASE common_ground CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'common_ground'@'127.0.0.1' IDENTIFIED BY 'YOUR_LOCAL_PASSWORD';
GRANT SELECT, INSERT, UPDATE, DELETE ON common_ground.* TO 'common_ground'@'127.0.0.1';
```

From the project root, import the schema into that new database with an administrator account:

```sh
mysql -u root -p common_ground < server/schema.sql
cp -n server/config.example.php server/config.local.php
```

Edit `server/config.local.php` with your host, port, database, username, and password. This file is gitignored. For Unix socket connections, use a `socket` key instead of `host`/`port`. `COMMON_GROUND_CONFIG=/absolute/path/config.php` can select a different configuration.

### Upgrading an existing database

For a database created before discussion tags were added, **back it up first** in phpMyAdmin (select `common_ground` → Export → Quick → SQL). Then select `common_ground` and import `server/migrations/001_discussion_tags.sql` using the Import tab. Run it **once**, not on a newly imported current `schema.sql`. The migration preserves existing discussions and topics; it assigns English as a provisional language tag to existing posts. Authors or administrators can correct tags using **Edit tags** on each discussion. Do not drop the original `category` column; the compatibility code still uses it for new discussions.

The application database user also needs `SELECT`, `INSERT`, `UPDATE`, and `DELETE` privileges on the new `tags` and `discussion_tags` tables. A database-wide grant as shown above already covers them. Restart the PHP server after updating the code, and rebuild/restart the Flutter app.

### 2. Start PHP and Flutter

In a separate terminal, from the project root:

```sh
php -S 127.0.0.1:8080 -t server/public server/public/index.php
```

`http://127.0.0.1:8080/health` checks API and database connectivity. Then:

```sh
flutter run -d linux
```

Register your account in the app. The database starts empty; create your club's first discussion after registering.

### 3. Grant administrator access

Register the intended administrator as a normal account, then run locally:

```sh
php server/bin/promote.php your-email@example.com
```

Log out and back in to show **Moderation**. Public registration cannot assign administrator privileges; PHP checks authorization for every moderation operation.

## Android and iOS

| Device | API address |
| --- | --- |
| Linux on the server computer | `http://127.0.0.1:8080` (default) |
| Standard Android emulator | `http://10.0.2.2:8080` (default) |
| iOS simulator on the server Mac | `http://127.0.0.1:8080` (default) |
| Physical Android/iOS device | Your computer's LAN IP, e.g. `http://192.168.1.20:8080` |

For a physical device, connect both devices to the same network, allow port 8080 through the computer's firewall, and bind PHP to the LAN:

```sh
php -S 0.0.0.0:8080 -t server/public server/public/index.php
flutter run -d DEVICE_ID --dart-define=API_BASE_URL=http://192.168.1.20:8080
```

Replace the IP and `DEVICE_ID` (`flutter devices` lists devices). `localhost` on a phone means the phone, not your computer. Plain HTTP is allowed only in debug builds; release builds require HTTPS.

```sh
# Android preview / connected-server APK
flutter build apk --debug --dart-define=PREVIEW=true
flutter build apk --debug --dart-define=API_BASE_URL=http://192.168.1.20:8080
```

The preview APK is at `build/app/outputs/flutter-apk/app-debug.apk`. On this machine, the system Java 27 installation lacks a compiler. This build succeeded using Android Studio's complete JDK:

```sh
cd android
JAVA_HOME=/opt/android-studio/jbr PATH=/opt/android-studio/jbr/bin:$PATH \
  ./gradlew assembleDebug -Pdart-defines=UFJFVklFVz10cnVl --console=plain
```

The encoded Dart define above is `PREVIEW=true`. Check Android SDK setup with `flutter doctor -v`; install command-line tools and accept licenses if requested. iOS builds require macOS, Xcode, and signing for physical devices; run Flutter on that Mac with the appropriate API address.

## Build a release (Android + Linux)

Release builds need a signing key and an **HTTPS** API address. Debug builds still allow local HTTP.

One-time key setup. The key is kept outside the repository so it cannot be committed or zipped by accident:

```sh
mkdir -p ~/keys
/opt/android-studio/jbr/bin/keytool -genkeypair -v \
  -keystore ~/keys/kebab-upload.jks -keyalg RSA -keysize 2048 \
  -validity 10000 -alias upload
```

Then create `android/key.properties` (gitignored) with the passwords and the absolute path:

```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=/home/you/keys/kebab-upload.jks
```

Back up the keystore **and** its passwords somewhere separate. Losing them prevents signing updates compatible with installations signed by that key. Keep passwords out of the hand-in package.

Package the hand-in:

```sh
tool/package_release.sh https://forum.example.sch.id
```

That builds a release APK signed with your key, a Linux bundle, and a copy of the server tree and docs, then writes checksums:

```
dist/kebab-1.0.0/
├── android/kebab-1.0.0.apk   (+ symbols/)
├── linux/kebab-1.0.0-linux-x64.tar.gz
├── server/
├── DEPLOY.md, README.md, SHA256SUMS
```

The APK refuses plain HTTP, so the domain must already serve HTTPS. `DEPLOY.md` covers the VPS setup. Bump the build number after `+` in `pubspec.yaml` for each update; Android rejects a lower version code as a downgrade. Bump the version name too when making a new hand-in directory.

The packaging script refuses to overwrite an existing release directory. A direct release build without `android/key.properties` will not use the debug signing key and may produce an unsigned APK; use the packaging script for hand-in builds.


## Customize the app

| Change | File |
| --- | --- |
| Colors, typography, radius, spacing, reading width, breakpoint | `lib/core/app_theme.dart` → `AppStyle` |
| Name, tagline, API defaults, topic/stance lists | `lib/core/app_config.dart` → `AppConfig` |
| Navigation and preview banner | `lib/features/shell.dart` |
| Forum, discussion, replies, compose/report forms | `lib/features/forum/` |
| Login/registration | `lib/features/auth/auth_page.dart` |
| Profiles and appearance | `lib/features/profile/profile_page.dart` |
| Admin screens | `lib/features/admin/admin_page.dart` |
| Notices, empty/loading/error states, layout | `lib/widgets/common.dart` |
| Repository interface, HTTP implementation, sample data | `lib/data/` |
| Launcher icon | `tool/generate_icons.py` (Python + Pillow); writes Android, iOS, and Linux assets |
| Tables / API routing | `server/schema.sql`, `server/public/index.php` |

To add a font, declare files under `fonts` in `pubspec.yaml` and set `AppStyle.fontFamily`. Translations live in `lib/l10n/app_en.arb` and `app_id.arb`; run `flutter gen-l10n` after editing them. The configured `AppConfig.tagline` is preserved as custom branding; only the original default tagline is translated automatically. Tag slugs are defined in `lib/core/app_config.dart`, labels in `lib/widgets/tag_picker.dart`, and database rows in `server/schema.sql`; add a migration for an existing database. Stance changes also require updating PHP allowed values and the MySQL ENUM. Launcher artwork is generated by `tool/generate_icons.py`; the technical identifiers (`org.schoolclub.common_ground`, Dart package `common_ground`, Linux binary `common_ground`) stay stable even though the product is named KEBAB. `AppConfig.name` changes Dart UI branding. `DESIGN.md` documents the implemented visual system.

## Architecture and limits

`ForumRepository` separates UI from data access. `ApiRepository` makes authenticated JSON requests; `PreviewRepository` supplies labeled sample data. PHP uses prepared queries, password hashing, hashed bearer tokens, basic login throttling, and server-enforced roles. Suspensions invalidate sessions.

Session tokens and appearance choices are held in memory: restarting requires login again and resets appearance to system. The interface-language choice is stored locally and survives restarts. API error messages may remain in English; discussion content is not translated. Server sessions expire after seven days. This school-project version has no password-reset/email-verification service, attachments, notifications, or pagination; discussion lists load together. iOS uses Cupertino tab navigation and route transitions with shared Material form controls.

## Verify

```sh
flutter analyze
flutter test
flutter build linux --debug --dart-define=PREVIEW=true
find server -name '*.php' -exec php -l {} \;
```

Backend checks require a **separate test database** named `common_ground_test`, imported from `server/schema.sql`, a dedicated PHP server using that database, and MariaDB root socket access for role setup. Never point these checks at club data; they create accounts/content and exercise deletion and suspension.

```sh
API_TEST_URL=http://127.0.0.1:8087 \
TEST_DB_SOCKET=/path/to/test-mariadb.sock \
python3 server/tests/integration.py
```

Optional widget-render captures (not emulator screenshots):

```sh
CAPTURE_UI=1 \
UI_TEST_FONT="$HOME/development/flutter_linux_3.44.8-stable/flutter/engine/src/flutter/txt/third_party/fonts/Roboto-Regular.ttf" \
flutter test test/forum_flows_test.dart
```

Set `UI_TEST_FONT` to a real Roboto font on your machine. The capture setup also loads the bundled Material icon font; without real fonts, Flutter's test placeholders are unsuitable for visual review.

Build/test results and remaining platform checks are recorded in `.impeccable/review/verification.md`.
