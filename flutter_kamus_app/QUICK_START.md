# Quick Start - Kamus Jepang-Indonesia

## Dalam 5 Menit

Jika Anda sudah memiliki Flutter dan Android SDK:

```bash
cd flutter_kamus_app
flutter pub get
flutter build apk --release
```

APK siap di: `build/app/outputs/flutter-apk/app-release.apk`

## Instalasi ke Device

```bash
# Via USB (recommended)
adb install build/app/outputs/flutter-apk/app-release.apk

# Atau via Flutter
flutter install
```

## Fitur Utama

✅ **Pencarian Offline** - Tidak perlu internet  
✅ **FTS5 Search** - Cari 299,833 entri instan  
✅ **Multiple Search** - Kanji, Kana, atau Arti  
✅ **Performa Cepat** - Database terindeks  

## Struktur File

```
flutter_kamus_app/
├── lib/                    # Source code Dart
│   ├── main.dart          # Entry point
│   ├── models/            # Data models
│   ├── services/          # Database & repository
│   └── screens/           # UI screens
├── assets/database/       # Database SQLite (117MB)
├── android/               # Konfigurasi Android
├── pubspec.yaml          # Dependencies
├── README.md             # Dokumentasi lengkap
├── BUILD_GUIDE.md        # Panduan build detail
└── QUICK_START.md        # File ini
```

## Troubleshooting

### "Flutter not found"
```bash
export PATH="$PATH:$HOME/flutter/bin"
```

### "Android SDK not found"
```bash
export ANDROID_HOME=$HOME/Android/Sdk
export PATH=$PATH:$ANDROID_HOME/tools
```

### "Database not found"
Pastikan file `assets/database/dictionary.db` ada (117MB)

## Next Steps

1. **Setup**: Ikuti BUILD_GUIDE.md untuk instalasi lengkap
2. **Build**: `flutter build apk --release`
3. **Test**: Install di device dan test semua fitur
4. **Deploy**: Upload ke Play Store atau bagikan APK

## Resources

- Flutter: https://flutter.dev
- Android: https://developer.android.com
- SQLite FTS5: https://www.sqlite.org/fts5.html

---

Untuk dokumentasi lengkap, baca **README.md** dan **BUILD_GUIDE.md**
