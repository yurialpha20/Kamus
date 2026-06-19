# Panduan Build Aplikasi Kamus Jepang-Indonesia

## Quick Start (5 Menit)

Jika Anda sudah memiliki Flutter SDK dan Android SDK terinstal:

```bash
cd flutter_kamus_app
flutter pub get
flutter build apk --release
# APK siap di: build/app/outputs/flutter-apk/app-release.apk
```

## Instalasi Lengkap (30 Menit)

### Step 1: Install Flutter SDK

#### macOS / Linux

```bash
# Download Flutter
git clone https://github.com/flutter/flutter.git -b stable

# Tambahkan ke PATH (tambahkan ke ~/.bashrc atau ~/.zshrc)
export PATH="$PATH:$HOME/flutter/bin"

# Verify
flutter --version
```

#### Windows

1. Download Flutter dari: https://flutter.dev/docs/get-started/install/windows
2. Extract ke folder (misal: `C:\flutter`)
3. Tambahkan `C:\flutter\bin` ke PATH
4. Buka Command Prompt baru dan jalankan:

```cmd
flutter --version
```

### Step 2: Setup Android SDK

#### Option A: Via Android Studio (Recommended)

1. Download Android Studio dari: https://developer.android.com/studio
2. Install Android Studio
3. Buka Android Studio → Settings → SDK Manager
4. Install:
   - Android SDK Platform 34 (API level 34)
   - Android SDK Build-Tools 34.0.0
   - Android SDK Platform-Tools
   - Android Emulator

#### Option B: Via Command Line

```bash
# Linux/macOS
export ANDROID_HOME=$HOME/Android/Sdk
export PATH=$PATH:$ANDROID_HOME/tools:$ANDROID_HOME/platform-tools

# Atau download SDK Command Line Tools dari:
# https://developer.android.com/studio#command-tools
```

### Step 3: Verify Installation

```bash
flutter doctor
```

Output yang diharapkan:

```
Doctor summary (to see all details, run flutter doctor -v):
[✓] Flutter (Channel stable, 3.24.0, on Linux 5.15.0)
[✓] Android toolchain - develop for Android devices (Android SDK version 34.0.0)
[✓] Linux toolchain - develop for Linux targets
[✓] Android Studio (version 2023.1)
[✓] VS Code (version 1.88.0)
[✓] Connected device (1 available)

• No issues found!
```

Jika ada warning, jalankan:

```bash
flutter doctor --android-licenses
# Accept semua licenses
```

## Build APK

### Release Build (Recommended untuk Production)

```bash
cd flutter_kamus_app

# Get dependencies
flutter pub get

# Build APK
flutter build apk --release

# Output: build/app/outputs/flutter-apk/app-release.apk
# Size: ~40-50 MB
```

### Debug Build (untuk Testing)

```bash
flutter build apk --debug

# Output: build/app/outputs/flutter-apk/app-debug.apk
# Size: ~100+ MB
```

### Split APK by Architecture

Untuk mengurangi ukuran APK:

```bash
flutter build apk --release --split-per-abi

# Output:
# - build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk (~30 MB)
# - build/app/outputs/flutter-apk/app-arm64-v8a-release.apk (~35 MB)
# - build/app/outputs/flutter-apk/app-x86-release.apk (~35 MB)
```

## Instalasi ke Device

### Via USB (Recommended)

```bash
# 1. Connect Android device via USB
# 2. Enable USB Debugging:
#    - Settings → Developer Options → USB Debugging
#    - (Jika Developer Options tidak terlihat: Settings → About → Tap Build Number 7x)

# 3. Verify connection
adb devices

# 4. Install APK
adb install build/app/outputs/flutter-apk/app-release.apk

# Atau gunakan Flutter:
flutter install
```

### Via Android Emulator

```bash
# 1. Start emulator
emulator -avd Pixel_4_API_30

# 2. Wait untuk emulator boot (2-3 menit)

# 3. Install
flutter install

# Atau manual:
adb install build/app/outputs/flutter-apk/app-release.apk
```

### Via File Manager

1. Copy file APK ke device via USB
2. Buka file manager di device
3. Tap file APK
4. Tap "Install"

## Build AAB untuk Google Play Store

```bash
# Build AAB (Android App Bundle)
flutter build appbundle --release

# Output: build/app/outputs/bundle/release/app-release.aab
```

### Upload ke Google Play Store

1. Buat akun Google Play Developer (biaya $25 one-time)
2. Buka Google Play Console
3. Create new app
4. Upload `app-release.aab`
5. Fill metadata (screenshots, description, etc.)
6. Submit untuk review

## Troubleshooting

### Problem: "flutter: command not found"

**Solution:**

```bash
# Add Flutter to PATH
export PATH="$PATH:$HOME/flutter/bin"

# Make it permanent (add to ~/.bashrc or ~/.zshrc)
echo 'export PATH="$PATH:$HOME/flutter/bin"' >> ~/.bashrc
source ~/.bashrc
```

### Problem: "Android SDK not found"

**Solution:**

```bash
# Set ANDROID_HOME
export ANDROID_HOME=$HOME/Android/Sdk
export PATH=$PATH:$ANDROID_HOME/tools:$ANDROID_HOME/platform-tools

# Verify
flutter doctor
```

### Problem: "Gradle build failed"

**Solution:**

```bash
# Clean build
flutter clean

# Get dependencies again
flutter pub get

# Try build again
flutter build apk --release
```

### Problem: "Database file not found"

**Solution:**

Pastikan file `assets/database/dictionary.db` ada:

```bash
ls -lh flutter_kamus_app/assets/database/dictionary.db

# Output harus:
# -rw-r--r-- 1 user user 117M Jun 17 03:00 dictionary.db
```

Jika tidak ada, copy dari home directory:

```bash
cp ~/dictionary.db flutter_kamus_app/assets/database/
```

### Problem: "APK installation failed"

**Solution:**

```bash
# Uninstall app lama
adb uninstall com.example.kamus_jp_id

# Install APK baru
adb install build/app/outputs/flutter-apk/app-release.apk
```

### Problem: "Emulator too slow"

**Solution:**

Gunakan hardware acceleration:

```bash
# Linux
emulator -avd Pixel_4_API_30 -gpu on

# macOS
emulator -avd Pixel_4_API_30 -gpu host

# Windows
emulator -avd Pixel_4_API_30 -gpu auto
```

## Performance Optimization

### Reduce APK Size

```bash
# Current size: ~40-50 MB
# Target: ~30 MB

# 1. Use split APK by architecture
flutter build apk --release --split-per-abi

# 2. Enable shrinking
# Edit android/app/build.gradle:
# buildTypes {
#     release {
#         shrinkResources true
#         minifyEnabled true
#     }
# }

# 3. Rebuild
flutter build apk --release
```

### Optimize Database Loading

Database sudah di-optimize dengan:

- **FTS5 indexing** untuk pencarian cepat
- **Batch loading** untuk efisiensi memori
- **Lazy loading** untuk initial startup

### Memory Usage

- **Startup**: ~50 MB
- **After search**: ~80-100 MB
- **Peak**: ~150 MB (dengan 100+ hasil pencarian)

## Testing

### Unit Tests

```bash
flutter test
```

### Integration Tests

```bash
flutter test integration_test/
```

### Manual Testing Checklist

- [ ] App launches successfully
- [ ] Search by definition works (FTS5)
- [ ] Search by kanji works
- [ ] Search by kana works
- [ ] Detail page displays correctly
- [ ] Copy button works
- [ ] No crashes on back button
- [ ] Works offline (disable WiFi/Mobile data)

## Development Workflow

### Hot Reload

```bash
flutter run

# In console:
# Press 'r' for hot reload
# Press 'R' for hot restart
# Press 'q' to quit
```

### Debug Mode

```bash
flutter run -v  # Verbose output
flutter run --debug
```

### Analyze Code

```bash
flutter analyze
```

## Release Checklist

- [ ] All features tested
- [ ] No console errors or warnings
- [ ] Database file verified (117 MB)
- [ ] APK size optimized (~30-50 MB)
- [ ] Tested on multiple devices
- [ ] Tested offline functionality
- [ ] Update version in pubspec.yaml
- [ ] Create release notes
- [ ] Sign APK for Play Store

## File Structure After Build

```
flutter_kamus_app/
├── build/
│   └── app/
│       └── outputs/
│           ├── flutter-apk/
│           │   ├── app-release.apk         ← Production APK
│           │   ├── app-debug.apk
│           │   ├── app-armeabi-v7a-release.apk
│           │   ├── app-arm64-v8a-release.apk
│           │   └── app-x86-release.apk
│           └── bundle/
│               └── release/
│                   └── app-release.aab     ← For Play Store
├── lib/
├── android/
├── assets/
└── pubspec.yaml
```

## Next Steps

1. **Build APK**: `flutter build apk --release`
2. **Test on Device**: Install dan test semua fitur
3. **Optimize**: Reduce APK size jika diperlukan
4. **Deploy**: Upload ke Play Store atau distribusikan APK

## Support & Resources

- Flutter Documentation: https://flutter.dev/docs
- Android Developer: https://developer.android.com
- SQLite Documentation: https://www.sqlite.org/docs.html
- FTS5 Guide: https://www.sqlite.org/fts5.html

## Version History

### v1.0.0
- Initial release
- 299,833 dictionary entries
- FTS5 search
- Offline functionality
