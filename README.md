## Menjalankan
1. Ekstrak ZIP, buka folder `perpustakaan` di VS Code.
2. Di Terminal:

       flutter create .
       flutter pub get
       dart run flutter_launcher_icons
       flutter run -d chrome

## Ke HP Android tanpa Android Studio
Pasang JDK dan "Android SDK Command-line Tools", lalu:

    sdkmanager "platform-tools"
    flutter doctor --android-licenses
    flutter doctor

Pasang platform/build-tools sesuai permintaan `flutter doctor`.
Aktifkan USB debugging di HP, sambungkan, lalu `flutter run`.
Membuat APK: `flutter build apk --release`
