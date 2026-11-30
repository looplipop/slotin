#!/usr/bin/env bash
# Pasang versi release dan hubungkan satu HP USB ke API lokal.
set -eu
proyek="$(cd "$(dirname "$0")/.." && pwd)"
apk="${1:-$proyek/../Slotin-Release.apk}"
[[ -r "$apk" ]] || { echo "APK tidak ditemukan. Berikan lokasi APK sebagai argumen."; exit 1; }
if ! adb -d get-state 2>/dev/null | grep -qx device; then
  echo "Aktifkan USB debugging pada satu HP yang tersambung dan izinkan komputer ini dari layar HP."
  adb devices -l
  exit 1
fi
if [[ "$(curl -s -o /dev/null -w '%{http_code}' --max-time 4 'http://127.0.0.1:8793/index.php?r=profil')" != 401 ]]; then
  echo "API atau database belum siap. Jalankan backend sesuai README, lalu ulangi."
  exit 1
fi
adb -d reverse tcp:8793 tcp:8793
adb -d install -r "$apk"
adb -d shell am start -W -n id.slotin.kampus/com.example.slotin.MainActivity
