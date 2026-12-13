# POEDCO (Poliwangi Education Company)

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%5E3.13.1-0175C2?logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-Offline--First-003B57?logo=sqlite&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Web%20%7C%20Android-2E7D32)
![Release](https://img.shields.io/badge/Release-v1.0.0-1565C0)

**Platform Administrasi Akademik & Portal Dosen (Offline-First)**

POEDCO (Poliwangi Education Company) adalah aplikasi lintas platform (Web dan Android) berbasis Flutter untuk mendukung alur kerja administrasi dosen dan perkuliahan. Aplikasi ini mengelola data mata kuliah dan kelas, pemantauan tugas serta tenggat waktu, rekapitulasi penilaian mahasiswa berbobot otomatis, hingga pencatatan Berita Acara Perkuliahan (BAP) dengan arsitektur MVVM berlapis dan penyimpanan SQLite offline-first.

---

## Tampilan Antarmuka & Identitas Merek

### Tampilan Desktop Web
<img src="assets/screenshots/desktop_preview.png" alt="Desktop Preview" width="100%" />

*Tampilan portal dosen layar lebar yang menampilkan ringkasan beban kerja, pengingat tenggat terdekat, tab filter geser, dropdown mata kuliah elevated, serta grid tugas responsif dua kolom.*

### Tampilan Responsif Mobile
<img src="assets/screenshots/responsive_preview.png" alt="Responsive Preview" width="360" />

*Tampilan mobile adaptif dengan kartu mata kuliah satu kolom, badge jadwal perkuliahan, dan navigasi bawah mengambang yang ramah dioperasikan dengan satu tangan.*

### Logo Resmi
<img src="assets/images/logo_poedco.png" alt="POEDCO Logo" width="160" />

*Logo resmi POEDCO (Poliwangi Education Company) yang digunakan pada favicon web, ikon peluncur Android, serta layar splash selamat datang.*

---

## Fitur Utama

- **Manajemen Mata Kuliah & Kurikulum:** CRUD lengkap untuk mata kuliah (`kodeMk`, `namaMk`, `kelas`, `sks`, `semester`, jadwal hari/jam, ruang/lab, dan ringkasan RPS) dengan proteksi relasi foreign key (`CourseHasTasksException`) agar mata kuliah yang masih memiliki tugas tidak terhapus secara tidak sengaja.
- **Pelacakan Tugas & Siklus Evaluasi:** Tambah, ubah, cari, filter, dan aksi geser cepat untuk penugasan (`Tugas Mandiri`, `Tugas Kelompok / PBL`, `Kuis`, `Praktikum`, `UTS`, `UAS`), lengkap dengan status `Berjalan`, `Tenggat Lewat`, `Selesai Dinilai`, serta indikator total bobot evaluasi per mata kuliah.
- **Sistem Penilaian & Rekap Akademik:** Pengelolaan daftar mahasiswa per kelas (input satuan atau tempel massal), pencatatan skor dan status pengumpulan, perhitungan otomatis Nilai Akhir berbobot dan Huruf Mutu (`A` hingga `E`), analitik kelas, serta ekspor salin rekap CSV ke clipboard.
- **Berita Acara Perkuliahan (BAP) & Presensi:** Pencatatan pertemuan ke-1 sampai 16 (`Luring` / `Daring`), daftar hadir mahasiswa (`Hadir`, `Izin`, `Sakit`, `Alpa`) dengan pintasan tandai semua hadir, serta deteksi persentase kehadiran di bawah `75%`.
- **Pengalaman Visual & Animasi Antarmuka:** Layar splash selamat datang (`POEDCO - Poliwangi Education Company`), efek parallax halus pada latar belakang, transisi tema Terang/Gelap yang tersimpan di `SharedPreferences`, tab filter geser, serta modal dan dropdown elevated kontras tinggi.
- **Penyimpanan Offline & Data Template:** Basis data SQLite lokal untuk Web, Desktop, dan Android dengan inisialisasi otomatis data contoh program studi TRPL serta chip pengisian cepat pada formulir.

---

## Teknologi & Panduan Memulai

| Lapisan | Teknologi / Paket (`pubspec.yaml`) |
|---|---|
| Framework Antarmuka | `flutter`, `cupertino_icons` (`^1.0.8`) |
| State & Arsitektur | `provider` (`^6.1.5+1`) dengan pola MVVM berlapis |
| Database Relasional Lokal | `sqflite` (`^2.4.6`), `path` (`^1.9.1`) |
| SQLite Lintas Platform | `sqflite_common_ffi` (`^2.4.7`), `sqflite_common_ffi_web` (`^1.3.2`) |
| Penyimpanan Preferensi | `shared_preferences` (`^2.3.2`) |
| Pengujian & Analisis | `flutter_test`, `flutter_lints` (`^6.0.0`) |

### Unduh APK Android

Installer Android (`POEDCO.apk`) tersedia langsung di halaman GitHub Releases:  
[Unduh POEDCO v1.0.0](https://github.com/heliosparta18/uas_pasepyan/releases/tag/v1.0.0)

### Menjalankan Secara Lokal & Build Produksi

```bash
# Clone repositori
git clone https://github.com/heliosparta18/uas_pasepyan.git
cd uas_pasepyan

# Pasang dependensi
flutter pub get

# Jalankan tes otomatis
flutter test

## Catatan Hasil Uji Manual

| Skenario Uji | Langkah | Hasil yang Diharapkan | Status |
|---|---|---|---|
| CRUD Mata Kuliah | Tambah, ubah, dan hapus mata kuliah kosong | Data tersimpan, berubah, dan terhapus dengan konfirmasi | Lulus |
| Integritas Relasi | Coba hapus mata kuliah yang masih punya tugas | Penghapusan ditolak dengan pesan error informatif | Lulus |
| CRUD Tugas | Tambah, filter/cari, ubah status, dan hapus tugas | Daftar & ringkasan terbarui sesuai aksi | Lulus |
| Penanda Terlambat | Buat tugas dengan tenggat kemarin & status `Belum Mulai` | Muncul penanda `Terlambat` dan terhitung di ringkasan | Lulus |
| Persistensi Data & Tema | Ubah tema Light/Dark, tutup paksa aplikasi, lalu buka kembali | Data mata kuliah, tugas, dan preferensi tema tetap tersimpan | Lulus |
| Mode Pesawat | Aktifkan mode pesawat, buka aplikasi, lakukan CRUD | Semua fitur berjalan normal tanpa koneksi internet | Lulus |

# Jalankan aplikasi (Web / Android)
flutter run -d chrome
flutter run

# Build rilis produksi
flutter build web --release
flutter build apk --release
```

---

## Kontributor

| Kontributor | Fokus Pengembangan |
|---|---|
| **Daffa** (`heliosparta18` / `Daffa`, 14 commit) | Inisialisasi proyek & manajemen repositori; seluruh arsitektur UI/UX Liquid Glass, efek parallax & animasi transisi; branding & splash welcome **POEDCO**; pengembangan Portal Dosen (Detail Mata Kuliah, Mahasiswa & Nilai berbobot otomatis + ekspor CSV, Presensi & BAP pertemuan 1-16, Pengumuman & Materi); migrasi SQLite v3 & auto-seed data TRPL; setup SQLite lintas platform (Web, Desktop, Android) serta rilis APK |
| **Ira Agustin** (`ira agustin`, 4 commit) | Skema awal SQLite, query `DatabaseHelper` & integritas relasi FK, `StudyRepository`, serta unit test aturan bisnis `isOverdue` |
| **Titah** (`titahwahyudianlestari-star`, 2 commit) | State management `TaskViewModel`, logika filter/ringkasan, diagram alur data, dan unit test perubahan state |
| **Endra** (`Lemmy`, 2 commit) | Persistensi tema offline `ThemeController` (`SharedPreferences`), integrasi `CourseViewModel`, serta widget test UI |
