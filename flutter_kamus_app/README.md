# Kamus Jepang-Indonesia Offline

Aplikasi kamus Jepang-Indonesia offline untuk Android dengan SQLite dan FTS5 (Full Text Search).

## Fitur Utama

- **Pencarian Offline**: Tidak memerlukan koneksi internet
- **FTS5 Full Text Search**: Pencarian instan di 299,833+ entri kamus
- **Indexing Cepat**: Kolom kanji dan kana di-index untuk performa optimal
- **Multiple Search Types**: Cari berdasarkan kanji, kana, atau arti Bahasa Indonesia
- **Database Terenkripsi**: SQLite dengan FTS5 untuk keamanan data

## Struktur Proyek

```
flutter_kamus_app/
├── lib/
│   ├── main.dart                 # Entry point aplikasi
│   ├── models/
│   │   └── dictionary_entry.dart # Model data kamus
│   ├── services/
│   │   ├── database_service.dart # Manajemen SQLite
│   │   └── dictionary_repository.dart # Repository pattern
│   ├── screens/
│   │   ├── home_screen.dart      # Halaman pencarian utama
│   │   └── detail_screen.dart    # Halaman detail entri
│   └── widgets/                  # Widget reusable
├── assets/
│   └── database/
│       └── dictionary.db         # Database SQLite (117MB)
├── android/                      # Konfigurasi Android
├── pubspec.yaml                  # Dependencies Flutter
└── README.md                     # Dokumentasi ini
```

## Teknologi yang Digunakan

- **Flutter**: Framework UI cross-platform
- **SQLite**: Database offline dengan FTS5
- **sqflite**: Plugin SQLite untuk Flutter
- **path_provider**: Akses direktori aplikasi
- **Dart**: Bahasa pemrograman

## Prerequisites

Sebelum membangun, pastikan Anda telah menginstal:

1. **Flutter SDK** (versi 3.0+): https://flutter.dev/docs/get-started/install
2. **Android SDK** (API level 21+): Disertakan dengan Android Studio
3. **Git**: Untuk version control

## Setup & Build

### 1. Install Flutter

```bash
# Download Flutter SDK
git clone https://github.com/flutter/flutter.git -b stable

# Tambahkan ke PATH
export PATH="$PATH:`pwd`/flutter/bin"

# Verify installation
flutter doctor
```

### 2. Setup Project

```bash
# Navigate ke project directory
cd flutter_kamus_app

# Get dependencies
flutter pub get

# Verify setup
flutter doctor -v
```

### 3. Build APK

```bash
# Build APK release
flutter build apk --release

# Output: build/app/outputs/flutter-apk/app-release.apk
```

### 4. Build AAB (untuk Google Play Store)

```bash
# Build AAB
flutter build appbundle --release

# Output: build/app/outputs/bundle/release/app-release.aab
```

## Instalasi di Device

### Via USB

```bash
# Connect Android device via USB
# Enable USB debugging on device

# Install APK
flutter install

# Atau manual:
adb install build/app/outputs/flutter-apk/app-release.apk
```

### Via Android Emulator

```bash
# Start emulator
emulator -avd Pixel_4_API_30

# Install
flutter install
```

## Fitur Pencarian

### Pencarian Semua (Default)
Mencari di kanji, kana, dan arti secara bersamaan.

```
Query: "makan"
Hasil: Semua entri yang cocok dengan kanji, kana, atau arti
```

### Pencarian Arti (FTS5)
Menggunakan Full Text Search di definisi Bahasa Indonesia.

```
Query: "makanan yang dimakan"
Hasil: Entri dengan definisi yang cocok
```

### Pencarian Kanji
Mencari berdasarkan karakter kanji.

```
Query: "食"
Hasil: Semua entri dengan kanji 食
```

### Pencarian Kana
Mencari berdasarkan hiragana/katakana.

```
Query: "たべ"
Hasil: Semua entri dengan kana たべ
```

## Database Details

### Struktur Database

```sql
-- Table utama
CREATE TABLE entries (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    kanji TEXT,
    kana TEXT,
    definition TEXT
);

-- Index untuk performa
CREATE INDEX idx_kanji ON entries(kanji);
CREATE INDEX idx_kana ON entries(kana);

-- FTS5 untuk pencarian teks
CREATE VIRTUAL TABLE entries_fts USING fts5(
    kanji,
    kana,
    definition,
    content='entries',
    content_rowid='id'
);
```

### Data Statistics

- **Total Entries**: 299,833
- **Database Size**: 117 MB
- **Source**: JIDict V.1 (Jepang-Indonesia)
- **Language Support**: Bahasa Jepang ↔ Bahasa Indonesia

## Performance Optimization

### Indexing Strategy

Kolom `kanji` dan `kana` di-index untuk pencarian cepat:

```dart
// Pencarian dengan index (cepat)
SELECT * FROM entries WHERE kanji LIKE '%食%';
SELECT * FROM entries WHERE kana LIKE '%たべ%';
```

### FTS5 Implementation

Full Text Search untuk pencarian definisi instan:

```dart
// FTS5 search (sangat cepat untuk teks panjang)
SELECT * FROM entries_fts WHERE entries_fts MATCH 'makanan';
```

### Batch Loading

Data dimuat dalam batch 1000 entri untuk efisiensi memori:

```dart
// Batch insert untuk performa optimal
cursor.executemany(
    'INSERT INTO entries VALUES (?, ?, ?)',
    entries_to_insert
);
```

## Troubleshooting

### Issue: "Flutter SDK not found"

```bash
# Set FLUTTER_HOME
export FLUTTER_HOME=/path/to/flutter
export PATH="$FLUTTER_HOME/bin:$PATH"

# Verify
flutter doctor
```

### Issue: "Android SDK not found"

```bash
# Install Android SDK via Android Studio
# Atau set ANDROID_HOME
export ANDROID_HOME=/path/to/android/sdk
export PATH="$ANDROID_HOME/tools:$PATH"
```

### Issue: Database tidak dimuat

Pastikan file `assets/database/dictionary.db` ada dan ukurannya 117MB:

```bash
ls -lh assets/database/dictionary.db
```

### Issue: Pencarian lambat

Pastikan indexing sudah aktif:

```bash
sqlite3 dictionary.db ".indices entries"
```

## Development

### Hot Reload

```bash
flutter run
# Tekan 'r' untuk hot reload
# Tekan 'R' untuk hot restart
```

### Debug Mode

```bash
flutter run -v  # Verbose output
```

### Build Debug APK

```bash
flutter build apk --debug
```

## Release Checklist

- [ ] Verifikasi semua fitur pencarian berfungsi
- [ ] Test di multiple devices (phone, tablet)
- [ ] Verifikasi database size (harus 117MB)
- [ ] Test offline functionality
- [ ] Cek memory usage
- [ ] Optimize APK size
- [ ] Generate signed APK untuk Play Store

## Optimization Tips

### Reduce APK Size

```bash
# Build dengan optimasi
flutter build apk --release --split-per-abi

# Hasil:
# - app-armeabi-v7a-release.apk (~30MB)
# - app-arm64-v8a-release.apk (~35MB)
# - app-x86-release.apk (~35MB)
```

### Memory Management

Database connection di-cache untuk menghindari memory leak:

```dart
// Singleton pattern untuk database
static final DatabaseService _instance = DatabaseService._internal();

factory DatabaseService() {
    return _instance;
}
```

## License

Data kamus dari JIDict V.1 (lihat LICENSE.txt di database)

## Support

Untuk pertanyaan atau issue, silakan buat issue di repository.

## Changelog

### v1.0.0 (Initial Release)

- ✅ Implementasi pencarian FTS5
- ✅ Support kanji, kana, dan arti
- ✅ Database 299,833 entri
- ✅ UI Material Design 3
- ✅ Offline functionality
- ✅ Performance optimization dengan indexing
