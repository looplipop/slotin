# Slotin

Aplikasi Android untuk melihat kegiatan kampus, memilih divisi yang masih memiliki kuota, dan memantau status pendaftaran. Aplikasi Flutter memanggil API PHP melalui HTTP. Hanya backend yang mengakses basis data.

## Menjalankan aplikasi lokal

1. Siapkan Flutter, Android SDK, emulator atau ponsel dengan USB debugging, PHP 8 dengan ekstensi PDO MySQL, dan MySQL atau MariaDB.
2. Buat database kosong bernama `slotin` dengan karakter utf8mb4. Impor `database/schema.sql` satu kali, misalnya dengan `mysql -u nama_pengguna -p slotin < database/schema.sql`. Skema menyediakan dua kegiatan DATA UJI.
3. Dari direktori proyek, isi variabel lingkungan server pada terminal lokal, lalu jalankan PHP. Gunakan akun yang memiliki izin baca dan tulis pada database ini.

```sh
export SLOTIN_DSN='mysql:host=127.0.0.1;dbname=slotin;charset=utf8mb4'
export SLOTIN_USER='nama_pengguna'
read -rs SLOTIN_PASSWORD
export SLOTIN_PASSWORD
php -S 127.0.0.1:8793 -t backend-api
```

4. Di terminal kedua, jalankan `flutter pub get`, lalu `flutter devices`. Untuk emulator standar, jalankan `flutter run -d emulator-5554` dengan ID perangkat yang terdeteksi. Alamat bawaan aplikasi adalah `http://10.0.2.2:8793/index.php`.
5. Untuk ponsel USB, jalankan `adb reverse tcp:8793 tcp:8793`, lalu `flutter run --dart-define=API_URL=http://127.0.0.1:8793/index.php`. Pada Apache, sajikan folder backend-api, teruskan variabel lingkungan ke PHP dan sesuaikan API_URL. HTTP lokal dipakai untuk build debug. Gunakan HTTPS untuk distribusi.
6. Daftarkan akun DATA UJI, masuk, pilih kegiatan dengan slot tersedia, isi alasan dan kontak, lalu periksa status Menunggu di Kegiatan Saya. Profil dapat diedit melalui tab Profil.

## Pengujian

Jalankan `flutter analyze`, `flutter test`, dan `php -l backend-api/index.php`. Untuk uji HTTP gunakan **database uji terpisah yang baru diimpor**. Jalankan server pengujian dengan empat pekerja melalui `PHP_CLI_SERVER_WORKERS=4 php -S 127.0.0.1:8793 -t backend-api` pada Linux, lalu `python3 test/api_blackbox.py`. Uji ini membuat akun dan menghabiskan kuota. Kembalikan konfigurasi server ke basis data demo sebelum presentasi.

## Berkas

- `lib/` berisi antarmuka, model slot dan layanan jaringan.
- `backend-api/index.php` menangani autentikasi, profil, daftar kegiatan dan transaksi pendaftaran.
- `database/schema.sql` menyimpan struktur dan data awal.
- `docs/` memuat laporan PDF, sumber laporan, rincian kode, panduan presentasi, naskah video, audit dan referensi.
- `test/` memuat tes Flutter, pemeriksaan API dan skrip dokumentasi emulator.

## Melengkapi laporan

Edit identitas, tahun akademik, serta tautan pengumpulan pada `docs/LAPORAN_UTS_PEMROGRAMAN_MOBILE_II.md`. Dari direktori docs, gunakan Pandoc dan XeLaTeX dengan font Times New Roman untuk mengekspor kembali.

```sh
pandoc LAPORAN_UTS_PEMROGRAMAN_MOBILE_II.md --pdf-engine=xelatex -o LAPORAN_UTS_PEMROGRAMAN_MOBILE_II.pdf
```

Buka PDF dan periksa cover serta lampiran sebelum mengunggahnya ke LMS. Gunakan basis data uji baru untuk demonstrasi jika seluruh slot telah terisi saat latihan.

Perangkat uji yang digunakan adalah AVD Pixel 3a API 34. Untuk presentasi dengan tampilan emulator, buka AVD melalui Android Studio Device Manager atau jalankan emulator dari Android SDK menggunakan nama AVD yang tersedia pada komputer. Daftar perangkat dapat diperiksa dengan `flutter emulators`. APK debug hasil kompilasi berada di `build/app/outputs/flutter-apk/app-debug.apk` setelah `flutter build apk --debug`.

## Memasang APK release pada ponsel

Kirim berkas `Slotin-Release.apk` kepada pengguna Android, buka APK, lalu pilih **Instal**. Untuk demo dengan backend lokal, jalankan PHP dan database sesuai langkah di atas. Hubungkan ponsel ke komputer server melalui USB, aktifkan USB debugging, izinkan koneksi pada ponsel, lalu jalankan:

```sh
adb devices
adb reverse tcp:8793 tcp:8793
```

Biarkan kabel terhubung selama memakai fitur akun dan kegiatan. Jika beberapa perangkat tersambung, gunakan `adb -s SERIAL reverse tcp:8793 tcp:8793` untuk masing-masing perangkat. Untuk penggunaan jarak jauh, siapkan API HTTPS dan masukkan alamatnya saat membangun APK.

Perintah untuk menghasilkan APK release demo yang sama:

```sh
flutter build apk --release --dart-define=API_URL=http://127.0.0.1:8793/index.php
```

Gradle menggunakan alias `slotin` dari keystore PKCS12 `release.p12` dan membaca sandinya dari berkas lokal `password` di `~/.config/slotin/signing/`. Lokasi dapat diatur melalui `SLOTIN_SIGNING_DIR`. Simpan cadangan privat kedua berkas supaya pembaruan berikutnya dapat dipasang dengan tanda tangan yang sama.

Pada Linux, setelah server aktif, jalankan `./tools/hubungkan-hp.sh` untuk menyambungkan port, memasang pembaruan, dan membuka Slotin di HP fisik. Skrip memilih perangkat USB meskipun emulator juga aktif. Ulangi setelah kabel dicabut atau HP dimulai ulang. Bila HP hanya muncul sebagai perangkat transfer berkas, aktifkan USB debugging melalui Opsi developer dan izinkan komputer ini pada layar HP.

Versi 0.1.1 menampilkan tenggat pada kartu kegiatan, menyediakan papan ketik sesuai isian, dan menampilkan ringkasan status pendaftaran milik akun pada tab Notifikasi. Ringkasan dibaca saat tab dibuka. Saat pengguna keluar dengan koneksi aktif, API membatalkan token sesi. Video dan lampiran layar laporan UTS mendokumentasikan versi 0.1.0.

## Demo internet 0.1.2

Bagikan **Slotin-Daring.apk** untuk demo dari HP mana pun yang terhubung ke internet. Nama aplikasi Android adalah **Slotin Daring**. Buat akun uji baru karena demo daring mempunyai database sendiri. Formulir menggunakan NIM dan email sebagai pengenal demo, tanpa verifikasi kepemilikan email. Gunakan data simulasi dan kata sandi yang khusus untuk demo.

Layar masuk dan daftar memakai susunan merek, kartu putih di atas gradien, ikon isian dan kontrol tampilan kata sandi yang diadaptasi dari Kelasin. Alur Slotin tetap menggunakan Flutter. Kode UI ada di lib/akses_akun.dart dan lib/screens.dart.

Untuk UTS, aplikasi **Slotin** menggunakan API PHP dan MySQL/MariaDB lokal. Untuk berbagi lewat internet, **Slotin Daring** menggunakan Supabase Edge Functions dan PostgreSQL. Skrip SQL di supabase/migrations membuat tabel privat, pembatasan percobaan autentikasi, dan transaksi kuota. Endpoint membaca token sesi untuk menentukan pemilik data. Tidak ada data akun dari laptop yang diimpor ke cloud.

Build demo daring:
```sh
SLOTIN_CLOUD_BUILD=1 flutter build apk --release --dart-define=API_URL=https://kwmqbixzxkksicqymhqq.supabase.co/functions/v1/slotin
```

Migrasi dan fungsi telah dipasang pada proyek khusus Slotin. Kelasin menjadi referensi desain saja. ZIP sumber mencakup kedua mode. Laporan awal, video dan tangkapan layar di lampiran menunjukkan progres versi lokal sebelumnya.

## Akun demo per perangkat (versi 0.1.3)

Tekan **Coba akun demo** di layar masuk. Pada pemakaian pertama, aplikasi membuat akun simulasi dengan identitas acak. Pada pemakaian berikutnya, akun yang sama dibuka kembali dengan kredensial yang disimpan di penyimpanan terenkripsi Android. Pendaftaran kegiatan tetap menggunakan kuota dari server. Menghapus data aplikasi atau memasang di HP lain menghasilkan akun demo baru.

Beranda menyediakan filter jenis kegiatan dan tarik untuk menyegarkan daftar. Tanggal pada kartu adalah tenggat pendaftaran. Tab Kegiatan Saya menyediakan tautan ke beranda ketika belum ada pendaftaran.

## Tampilan berdasarkan mockup laporan (0.1.4)

Beranda, Detail kegiatan, Form daftar, dan Kegiatan Saya mengikuti empat rancangan pada dokumen *laporan uts pemrograman mobile 2.docx*. Kuota berasal dari server. Formulir menonaktifkan divisi yang penuh dan membuka riwayat setelah pendaftaran tersimpan. Tab Saya buat menampilkan kegiatan yang dimiliki akun. Pembuatan kegiatan dan persetujuan pendaftar melalui aplikasi masih berada di luar versi ini.

Untuk basis data lokal baru, impor database/schema.sql. Untuk basis data versi 0.1.3, jalankan database/upgrade_0_1_4.sql sekali. Impor database/kegiatan_demo.sql untuk menambahkan contoh kegiatan dan slot saat demonstrasi. Pada versi daring, data contoh berasal dari migrasi Supabase.

Untuk menguji alur tampilan terhadap PHP/MySQL, gunakan basis data uji dengan kegiatan contoh di atas dan minimal satu slot Responden yang tersedia. Setiap eksekusi membuat satu akun uji dan mengambil satu slot.

```sh
flutter test --dart-define=SLOTIN_UJI_LOKAL=true --dart-define=API_URL=http://127.0.0.1:8793/index.php test/alur_api_test.dart
```

## Demo mahasiswa dan penyelenggara (0.1.6)

Pilih **Demo mahasiswa** untuk membuka tiga contoh riwayat di **Kegiatan Saya → Saya daftar**. Pilih **Demo penyelenggara** untuk membuka **Saya buat**. Kedua akun memakai identitas berbeda yang tersimpan di perangkat. Pada satu HP, keluar lewat Profil untuk berganti akun. Data contoh disiapkan sekali per akun dan mencakup status Menunggu, Diterima, serta Ditolak.

Buka **Pekan Kreatif · Demo …** dari Saya buat. Empat contoh pendaftar sudah tersedia. Terima atau tolak pendaftaran berstatus Menunggu dan konfirmasikan keputusan. Setiap penolakan mengembalikan satu tempat. Dengan dua HP, bagikan judul kegiatan beserta nomornya agar teman bisa mendaftar ke kegiatan yang sama. Tekan ikon muat ulang untuk melihat pendaftar baru. Mahasiswa dapat memeriksa hasilnya dengan membuka kembali Saya daftar. Gunakan identitas simulasi untuk latihan.

Tombol **Buat kegiatan** menerbitkan kepanitiaan dengan satu divisi pilihan dan masa pendaftaran tujuh hari. Hanya pemilik kegiatan yang dapat melihat daftar pendaftar dan mengambil keputusan. Riwayat mahasiswa contoh dan pendaftar contoh disertakan sebagai data latihan.

Untuk memperbarui basis data PHP/MySQL versi 0.1.4 atau 0.1.5, impor database/upgrade_0_1_6.sql sekali. Instalasi baru menggunakan database/schema.sql. Uji kedua peran pada server uji dengan python test/demo_penyelenggara.py. Alamat server dapat diatur lewat SLOTIN_TEST_URL.
