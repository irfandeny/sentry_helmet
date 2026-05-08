# Sentry Helmet

Aplikasi emergency response dan tracking berbasis Flutter yang memungkinkan pengguna untuk mengirim sinyal darurat, melacak lokasi real-time, dan mengelola profil keselamatan mereka.

![Sentry Helmet App](assets/utama.png)

## 📋 Daftar Isi

- [Tentang Project](#tentang-project)
- [Fitur Utama](#fitur-utama)
- [Tech Stack](#tech-stack)
- [Requirements](#requirements)
- [Instalasi](#instalasi)
- [Cara Menjalankan](#cara-menjalankan)
- [Struktur Project](#struktur-project)
- [Kontribusi](#kontribusi)
- [License](#license)

## 🎯 Tentang Project

Sentry Helmet adalah aplikasi mobile yang dirancang untuk meningkatkan keselamatan pengguna dengan menyediakan fitur emergency response dan real-time location tracking. Aplikasi ini mengintegrasikan Firebase untuk real-time database dan Supabase untuk backend services yang robust.

## ✨ Fitur Utama

- **🚨 Emergency Alert**: Kirim sinyal darurat dengan satu tap
- **📍 Real-time Tracking**: Lacak lokasi pengguna secara real-time menggunakan peta interaktif
- **👤 User Authentication**: Sistem login dan registrasi yang aman
- **👥 Profile Management**: Kelola profil pengguna dan pengaturan keselamatan
- **🔔 Notifications**: Terima notifikasi untuk emergency alerts dan updates
- **⚙️ Settings**: Customize preferensi aplikasi sesuai kebutuhan

## 🛠 Tech Stack

- **Frontend**: Flutter 3.9.2+
- **Backend**: Firebase & Supabase
- **Database**: Firebase Realtime Database
- **Maps**: flutter_map dengan OpenStreetMap
- **Authentication**: Firebase Authentication
- **State Management**: GetX (atau controller yang digunakan)
- **Utilities**:
  - url_launcher untuk membuka URL eksternal
  - flutter_dotenv untuk environment variables
  - latlong2 untuk koordinat geografis

## 📦 Requirements

Sebelum menjalankan aplikasi, pastikan Anda memiliki:

- **Flutter SDK**: >= 3.9.2
- **Dart**: >= 3.9.2
- **Android Studio** (untuk development Android) atau **Xcode** (untuk development iOS)
- **Git** (untuk version control)
- **Firebase Project** (sudah dikonfigurasi)
- **Supabase Project** (sudah dikonfigurasi)

### Setup Environment Variables

1. Buat file `.env` di root project
2. Tambahkan konfigurasi Supabase dan Firebase:
   ```
   SUPABASE_URL=your_supabase_url
   SUPABASE_ANON_KEY=your_supabase_anon_key
   ```

## 📥 Instalasi

### 1. Clone Repository

```bash
git clone https://github.com/irfandeny/sentry_helmet.git
cd sentryhelmet
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Konfigurasi Firebase & Supabase

- Pastikan `google-services.json` sudah ada di `android/app/`
- Pastikan file konfigurasi iOS sudah ada di `ios/Runner/`
- Setup environment variables di file `.env`

## 🚀 Cara Menjalankan

### Jalankan di Semua Platform

```bash
flutter run
```

### Jalankan di Platform Spesifik

**Android:**

```bash
flutter run -d android
```

**iOS:**

```bash
flutter run -d ios
```

**Windows:**

```bash
flutter run -d windows
```

**Web:**

```bash
flutter run -d web
```

**Linux:**

```bash
flutter run -d linux
```

### Development Mode dengan Hot Reload

```bash
flutter run
```

Ketika aplikasi sedang berjalan, tekan `r` di terminal untuk hot reload atau `R` untuk hot restart.

## 📁 Struktur Project

```
lib/
├── main.dart                 # Entry point aplikasi
├── pages/                    # Halaman-halaman UI
│   ├── home_page.dart
│   ├── login_page.dart
│   ├── register_page.dart
│   ├── emergency_page.dart
│   ├── tracking_page.dart
│   ├── profile_page.dart
│   ├── notifications_page.dart
│   └── setting_page.dart
├── controllers/              # Business logic & state management
│   ├── emergency_controller.dart
│   ├── login_controller.dart
│   ├── register_controller.dart
│   └── tracking_controller.dart
└── widgets/                  # Reusable widgets

android/                       # Platform-specific Android code
ios/                          # Platform-specific iOS code
windows/                      # Platform-specific Windows code
web/                          # Platform-specific Web code
linux/                        # Platform-specific Linux code
macos/                        # Platform-specific macOS code
```

## 🤝 Kontribusi

Kontribusi sangat diterima! Untuk berkontribusi:

1. Fork repository ini
2. Buat branch feature (`git checkout -b feature/AmazingFeature`)
3. Commit perubahan Anda (`git commit -m 'Add some AmazingFeature'`)
4. Push ke branch (`git push origin feature/AmazingFeature`)
5. Buat Pull Request

## 📄 License

Project ini dilisensikan di bawah MIT License - lihat file [LICENSE](LICENSE) untuk detail lebih lanjut.

---

## 📞 Support

Jika ada pertanyaan atau issues, silakan buat issue di repository ini atau hubungi developer.

**Repository**: [github.com/irfandeny/sentry_helmet](https://github.com/irfandeny/sentry_helmet)
