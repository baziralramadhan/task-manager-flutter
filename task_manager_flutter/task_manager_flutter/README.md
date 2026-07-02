# Task Manager Flutter

Implementasi kode sesuai rencana: Firebase Auth, CRUD Task dengan SQLite, notifikasi deadline, Provider, UI responsif & animasi.

## Struktur Folder
```
lib/
  models/task.dart              -> Model Task (toMap/fromMap)
  database/database_helper.dart -> CRUD SQLite (singleton)
  services/notification_service.dart -> Jadwal notifikasi deadline
  providers/auth_provider.dart  -> State login/register/logout (Firebase Auth)
  providers/task_provider.dart  -> State daftar task + hubungkan DB & notifikasi
  screens/splash_screen.dart
  screens/login_screen.dart
  screens/register_screen.dart
  screens/home_screen.dart      -> List/Grid responsif (LayoutBuilder)
  screens/add_edit_task_screen.dart
  widgets/task_card.dart        -> Kartu task + animasi + swipe delete
  main.dart                     -> Entry point + init Firebase & notifikasi
```

## Cara Menjalankan

1. **Buat project Flutter baru** (jika belum ada):
   ```
   flutter create task_manager_flutter
   ```
   Lalu salin/timpa folder `lib/` dan `pubspec.yaml` dari hasil ini ke project tersebut.

2. **Install dependency:**
   ```
   flutter pub get
   ```

3. **Setup Firebase** (wajib, karena pakai Firebase Auth):
   - Buat project di https://console.firebase.google.com
   - Aktifkan **Authentication > Sign-in method > Email/Password**
   - Jalankan FlutterFire CLI untuk generate konfigurasi otomatis:
     ```
     dart pub global activate flutterfire_cli
     flutterfire configure
     ```
     Ini akan membuat file `lib/firebase_options.dart` dan mengaitkan app Android/iOS ke project Firebase kamu.
   - Jika menggunakan `firebase_options.dart`, update `main.dart`:
     ```dart
     await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
     ```

4. **Android — izin notifikasi & exact alarm** (tambahkan di `android/app/src/main/AndroidManifest.xml`):
   ```xml
   <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
   <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
   <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
   ```

5. **Jalankan aplikasi:**
   ```
   flutter run
   ```

## Catatan
- Kolom SQLite: `id, title, description, deadline, isCompleted` sesuai rencana.
- Notifikasi otomatis dijadwalkan saat task dibuat, dan dibatalkan/diatur ulang saat task diedit/dihapus/selesai.
- UI responsif: Home Screen otomatis berubah dari list (mobile) ke grid (layar > 700px) memakai `LayoutBuilder`.
- Animasi: transisi halaman default Flutter, `AnimatedContainer` pada kartu task, dan swipe-to-delete (`Dismissible`).
