# TaskFlow - ### 🚀 **Fitur Aplikasi:**

**Fitur yang Sudah Berfungsi:**
- **Splash Screen** dengan animasi fade dan auto-navigation
- **Login System** dengan form validation dan loading state  
- **Dashboard** dengan statistics cards dan task filtering
- **Task Management** (Create, Read, Update, Delete tasks)
- **Priority System** (Low, Medium, High, Urgent)
- **Category System** (Work, Personal, Health, Learning, Shopping)
- **Due Date Selection** dengan date/time picker
- **Status Tracking** (Pending, In Progress, Completed)
- **Task Status Toggle** (mark complete/incomplete)
- **Navigation** antar semua halaman
- **About Dialog** di halaman profile
- **Logout Functionality**

**Fitur yang Dinonaktifkan (Coming Soon):**
- Push Notifications
- Dark Mode
- Language Selection  
- Search Tasks
- Profile Picture Upload
- Export Data
- Help Center & Support
- Social Login (Google, Facebook, Apple)ement App

TaskFlow adalah aplikasi manajemen tugas yang dibangun dengan Flutter. Aplikasi ini memungkinkan pengguna untuk membuat, mengelola, dan melacak tugas mereka dengan antarmuka yang modern dan responsif.

## Fitur Utama

### ✅ Kriteria Submission Dicoding
- **Stateless Widget**: Digunakan untuk komponen UI seperti `TaskCard`, `StatsCard`, dan layout komponen
- **Stateful Widget**: Digunakan untuk halaman yang memiliki state seperti `HomePage`, `LoginPage`, `TaskDetailPage`, dan `ProfilePage`
- **Navigation**: Implementasi navigasi antar halaman menggunakan `Navigator` dan named routes
- **Responsive Design**: Layout yang menyesuaikan ukuran layar untuk mobile dan web browser
- **No Overflow**: Semua layout menggunakan `SingleChildScrollView`, `LayoutBuilder`, dan `Flexible` widgets

### 🚀 Fitur Aplikasi
- **Splash Screen**: Halaman loading dengan animasi saat aplikasi dimulai
- **Login System**: Form login dengan validasi dan UI yang menarik
- **Dashboard**: Halaman utama dengan statistik tugas dan daftar tugas
- **Task Management**: Membuat, mengedit, dan menghapus tugas
- **Priority System**: Sistem prioritas tugas (Low, Medium, High, Urgent)
- **Category System**: Kategorisasi tugas (Work, Personal, Health, Learning, Shopping)
- **Due Date**: Pengaturan tanggal dan waktu deadline
- **Status Tracking**: Melacak status tugas (Pending, In Progress, Completed)
- **Profile Management**: Halaman profil dengan pengaturan aplikasi

## Struktur Project

```
lib/
├── main.dart                 # Entry point aplikasi
├── models/
│   └── task.dart            # Model data untuk Task
├── pages/
│   ├── splash_page.dart     # Halaman splash screen
│   ├── login_page.dart      # Halaman login
│   ├── home_page.dart       # Halaman utama dashboard
│   ├── task_detail_page.dart # Halaman detail/edit tugas
│   └── profile_page.dart    # Halaman profil pengguna
└── widgets/
    ├── task_card.dart       # Widget card untuk menampilkan tugas
    └── stats_card.dart      # Widget card untuk statistik
```

## Screenshot Aplikasi

Aplikasi ini memiliki design yang terinspirasi dari wireframe modern dengan:
- Material Design yang konsisten
- Color scheme biru sebagai primary color
- Cards dan elevasi untuk depth
- Typography yang jelas dan readable
- Responsive layout untuk berbagai ukuran layar

## Teknologi yang Digunakan

- **Flutter SDK**: Framework utama untuk pengembangan
- **Material Design**: Design system untuk UI components
- **Dart**: Bahasa pemrograman

## Cara Menjalankan

1. Pastikan Flutter SDK sudah terinstall
2. Clone atau download project ini
3. Buka terminal di direktori project
4. Jalankan `flutter pub get` untuk install dependencies
5. Jalankan `flutter run` untuk menjalankan aplikasi

## Widget yang Diimplementasikan

### Stateless Widgets:
- `MyApp` (main.dart)
- `TaskCard` (widgets/task_card.dart)
- `StatsCard` (widgets/stats_card.dart)

### Stateful Widgets:
- `SplashPage` - Animasi loading dan navigasi otomatis
- `LoginPage` - Form input dengan validasi dan state management
- `HomePage` - Dashboard dengan filtering dan state management tugas
- `TaskDetailPage` - Form untuk create/edit tugas dengan berbagai state
- `ProfilePage` - Pengaturan aplikasi dengan state management preferences

## Navigasi

Aplikasi menggunakan named routes untuk navigasi:
- `/` - Splash Page
- `/login` - Login Page  
- `/home` - Home Page
- `/task-detail` - Task Detail Page
- `/profile` - Profile Page

## Responsive Design

- Menggunakan `LayoutBuilder` untuk menyesuaikan layout berdasarkan ukuran layar
- Grid layout yang adaptif (1 kolom di mobile, 2-4 kolom di tablet/desktop)
- Padding dan spacing yang menyesuaikan lebar layar
- Font size dan icon size yang responsive

## Author

Dibuat untuk memenuhi submission Dicoding - Belajar Membuat Aplikasi Flutter untuk Pemula.
