# Legend of Immortal Realms

Game action RPG kultivasi 2D top-down untuk Android, dibangun dengan Flutter + Flame.

## Fitur prototipe v1
- Eksplorasi Hutan Roh Kuno dan Dungeon.
- Gerak joystick layar sentuh.
- Serangan normal dan skill area real-time.
- Monster biasa, elite, dan bos Naga Purba (placeholder gameplay).
- EXP, level, tingkat kultivasi, HP, Qi, koin spiritual.
- Loot otomatis, inventory, dan gudang.
- Upgrade senjata menggunakan koin dalam game.
- Penyimpanan lokal otomatis menggunakan SharedPreferences.
- GitHub Actions untuk build APK release.

## Build lokal
1. Pasang Flutter stable dan Android SDK.
2. Jalankan `flutter pub get`.
3. Jalankan `flutter run`.
4. Build APK: `flutter build apk --release`.

## Build lewat GitHub
1. Buat repository GitHub baru.
2. Upload seluruh isi folder proyek ini ke branch `main`.
3. Buka tab **Actions**.
4. Jalankan workflow **Build Legend of Immortal Realms APK**.
5. Setelah selesai, unduh artifact `legend-of-immortal-realms-apk`.

## PIN toko khusus
File `lib/main.dart` memiliki konstanta `adminPin` sebagai tempat konfigurasi PIN lokal prototipe.
Ganti nilai default sebelum membagikan APK.

**Catatan keamanan:** game ini sepenuhnya offline. PIN yang disimpan di dalam aplikasi bukan sistem keamanan kuat; pengguna yang membongkar APK berpotensi menemukannya. Untuk kontrol admin yang benar-benar aman diperlukan server atau mekanisme otorisasi eksternal.

## Catatan versi
Ini adalah fondasi playable/prototype, bukan game final berisi aset ilustrasi anime produksi, animasi sprite, cerita panjang, semua wilayah, atau sistem bos lengkap. Grafis saat ini digambar secara prosedural agar APK awal ringan dan bisa langsung diuji. Aset karakter, monster, peta, efek, audio, dan konten dapat dikembangkan bertahap.
