<p align="center"><img src="assets/brand/slotin.png" width="108" alt="Logo aplikasi Slotin"></p>

# Slotin

**Temukan kegiatan, amankan slotmu.**

Slotin adalah aplikasi Android untuk pendaftaran kegiatan kampus. Mahasiswa bisa mencari kegiatan, memilih divisi yang masih membuka pendaftaran, lalu memantau hasilnya. Penyelenggara bisa menentukan kuota per divisi dan memutuskan pendaftaran langsung dari ponsel. Aplikasi ini dikembangkan untuk UTS Pemrograman Mobile II.

## Unduh untuk Android

| Pilihan | Kapan digunakan |
| --- | --- |
| **[Unduh Slotin Daring](https://github.com/looplipop/slotin/releases/download/v0.1.8/Slotin-Daring.apk)** | Untuk mencoba sendiri atau bersama teman. Cukup pasang APK dan sambungkan ponsel ke internet. |
| [Unduh Slotin Lokal](https://github.com/looplipop/slotin/releases/download/v0.1.8/Slotin-Release.apk) | Untuk praktikum dengan server PHP dan basis data di komputer. Ikuti panduan koneksi USB di bawah. |

Kedua APK versi **0.1.8** dapat dipasang berdampingan. Setiap versi memakai basis data sendiri. [Lihat halaman rilis](https://github.com/looplipop/slotin/releases/tag/v0.1.8).

## Tampilan aplikasi

Tangkapan layar Android berikut menggunakan akun dan kegiatan demo. Klik gambar untuk melihat ukuran aslinya.

| Beranda | Detail kegiatan | Pilih slot |
| :---: | :---: | :---: |
| [<img src="assets/screenshots/beranda.png" alt="Beranda" width="240">](assets/screenshots/beranda.png) | [<img src="assets/screenshots/detail.png" alt="Detail kegiatan" width="240">](assets/screenshots/detail.png) | [<img src="assets/screenshots/form.png" alt="Pilih slot" width="240">](assets/screenshots/form.png) |

| Status pendaftaran | Kegiatan yang dibuat | Kelola pendaftar |
| :---: | :---: | :---: |
| [<img src="assets/screenshots/riwayat.png" alt="Status pendaftaran" width="240">](assets/screenshots/riwayat.png) | [<img src="assets/screenshots/sayabuat.png" alt="Kegiatan yang dibuat" width="240">](assets/screenshots/sayabuat.png) | [<img src="assets/screenshots/pendaftar.png" alt="Kelola pendaftar" width="240">](assets/screenshots/pendaftar.png) |

## Coba alur pendaftaran

1. **Sebagai mahasiswa**, pilih **Demo mahasiswa** di layar masuk. Buka kegiatan dari Beranda, lihat tenggat dan sisa kuota, lalu pilih divisi. Isi alasan dan kontak untuk mengirim pendaftaran.
2. Buka **Kegiatan Saya → Saya daftar**. Pendaftaran yang baru dikirim berstatus **Menunggu**. Akun demo juga memuat contoh pendaftaran **Diterima** dan **Ditolak**.
3. **Sebagai penyelenggara**, keluar melalui Profil dan pilih **Demo penyelenggara**. Buka **Kegiatan Saya → Saya buat**, pilih kegiatan **Pekan Kreatif** milik akun demo, lalu buka daftar pendaftarnya. Pilih pendaftaran berstatus Menunggu untuk menerima atau menolaknya. Saat pendaftaran ditolak, satu tempat kembali tersedia.

Untuk mencoba bersama teman, gunakan **Slotin Daring** di kedua ponsel. Penyelenggara membagikan judul kegiatan beserta nomor demonya agar mahasiswa menemukan kegiatan yang sama. Setelah mahasiswa mendaftar, penyelenggara dapat memuat ulang daftar pendaftar. Gunakan identitas dan kontak simulasi saat mencoba.

## Fitur aplikasi

| Bagian | Yang bisa dilakukan |
| --- | --- |
| Beranda dan detail | Menyaring kegiatan menurut jenisnya serta melihat tenggat, divisi, dan kuota yang tersedia. |
| Pendaftaran | Memilih slot dan mengirim alasan serta kontak. Server memeriksa pendaftaran ganda dan kuota sebelum menyimpan data. |
| Kegiatan Saya | Memeriksa riwayat pendaftaran atau membuka kegiatan yang dibuat sendiri. |
| Pengelolaan kegiatan | Membuat kepanitiaan dengan satu divisi, menetapkan kuota, dan meninjau pendaftar sebagai pemilik kegiatan. |
| Notifikasi dan profil | Melihat ringkasan status, memperbarui profil, atau keluar untuk berganti akun demo. |

## Teknologi dan kode sumber

Antarmuka kedua APK menggunakan **Flutter, Dart, dan Material 3**. Kotlin digunakan pada titik masuk Android. Saat pengguna mengirim formulir, aplikasi menghubungi API melalui HTTP atau HTTPS. API memeriksa permintaan, membaca atau menulis data, lalu mengembalikan hasil untuk ditampilkan.

| Bagian | Implementasi | Lokasi |
| --- | --- | --- |
| Aplikasi Android | Layar Flutter, navigasi, akun demo, dan permintaan ke API | [lib](lib/) · [proyek Android](android/) |
| Server lokal | PHP native dan PDO dengan MySQL atau MariaDB | [backend-api](backend-api/) · [skema dan data uji](database/) |
| Server daring | Supabase Edge Functions dengan TypeScript dan PostgreSQL | [fungsi API](supabase/functions/slotin/) · [migrasi SQL](supabase/migrations/) |
| Pengujian | Tes Flutter dan skenario API untuk mahasiswa serta penyelenggara | [test](test/) |

## Menjalankan proyek lokal

Siapkan Flutter, Android SDK, PHP 8 dengan ekstensi PDO MySQL, serta MySQL atau MariaDB. Jalankan perintah berikut dari direktori proyek.

**1. Siapkan basis data.** Buat basis data kosong bernama `slotin` dengan set karakter `utf8mb4`. Impor skema, lalu tambahkan contoh kegiatan jika diperlukan.

```sh
mysql -u nama_pengguna -p slotin < database/schema.sql
mysql -u nama_pengguna -p slotin < database/kegiatan_demo.sql
```

**2. Jalankan API.** Ganti `nama_pengguna` dengan pengguna basis data lokal. Di terminal Bash, masukkan kata sandinya saat diminta.

```bash
export SLOTIN_DSN='mysql:host=127.0.0.1;dbname=slotin;charset=utf8mb4'
export SLOTIN_USER='nama_pengguna'
read -rsp 'Kata sandi basis data: ' SLOTIN_PASSWORD
echo
export SLOTIN_PASSWORD
php -S 127.0.0.1:8793 -t backend-api
```

**3. Buka aplikasi.** Di terminal kedua, jalankan `flutter pub get` dan `flutter devices`. Untuk emulator Android standar, gunakan perintah berikut. Sesuaikan ID emulator dengan hasil di komputer.

```sh
flutter run -d emulator-5554
```

Emulator mengakses API melalui `10.0.2.2:8793`. Untuk ponsel fisik di Linux, aktifkan USB debugging, sambungkan kabel, dan izinkan komputer pada layar ponsel. Skrip berikut memasang APK lokal yang sudah diunduh dan menghubungkan port ponsel dengan server di komputer.

```sh
bash tools/hubungkan-hp.sh /lokasi/unduhan/Slotin-Release.apk
```

<details>
<summary>Pengujian, pembuatan APK, dan pembaruan basis data</summary>

### Pengujian

```sh
flutter analyze
flutter test
php -l backend-api/index.php
```

Untuk pengujian integrasi, gunakan basis data uji tersendiri yang berisi kegiatan contoh. Pengujian membuat akun dan menggunakan kuota. Untuk skenario permintaan bersamaan di Linux, jalankan API dengan empat pekerja.

```sh
PHP_CLI_SERVER_WORKERS=4 php -S 127.0.0.1:8793 -t backend-api
```

Di terminal lain, jalankan pengujian yang dibutuhkan.

```sh
python3 test/api_blackbox.py
python3 test/demo_penyelenggara.py
flutter test --dart-define=SLOTIN_UJI_LOKAL=true --dart-define=API_URL=http://127.0.0.1:8793/index.php test/alur_api_test.dart
```

### APK rilis

Gradle membaca keystore PKCS12 bernama `release.p12` dengan alias `slotin` dan berkas sandi `password` dari direktori privat `~/.config/slotin/signing/`. Untuk memakai lokasi lain, atur `SLOTIN_SIGNING_DIR`.

```sh
# Ponsel USB yang terhubung ke server lokal melalui adb reverse
flutter build apk --release --dart-define=API_URL=http://127.0.0.1:8793/index.php

# Demo daring
SLOTIN_CLOUD_BUILD=1 flutter build apk --release --dart-define=API_URL=https://kwmqbixzxkksicqymhqq.supabase.co/functions/v1/slotin
```

### Migrasi instalasi lama

Untuk basis data lokal versi 0.1.3, terapkan [upgrade 0.1.4](database/upgrade_0_1_4.sql), lalu [upgrade 0.1.6](database/upgrade_0_1_6.sql). Instalasi versi 0.1.4 atau 0.1.5 cukup menerapkan upgrade 0.1.6. Instalasi baru menggunakan [schema.sql](database/schema.sql).

</details>

## Perkembangan aplikasi

| Versi | Perubahan |
| --- | --- |
| 0.1.1 | Tenggat pada kartu kegiatan dan ringkasan status pada tab Notifikasi. |
| 0.1.2–0.1.3 | Demo daring dan akun simulasi per perangkat agar aplikasi dapat dicoba melalui internet. |
| 0.1.4 | Penyesuaian Beranda, Detail Kegiatan, formulir, dan riwayat pendaftaran dengan mockup. |
| 0.1.6 | Demo mahasiswa dan penyelenggara, pembuatan kegiatan, serta penerimaan dan penolakan pendaftar. |
| 0.1.8 | Ikon Android terbaru serta distribusi APK daring dan lokal melalui GitHub Releases. |
