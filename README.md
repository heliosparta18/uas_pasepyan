# Pengelola Tugas Kuliah (Offline-First Flutter App)

Aplikasi Flutter **offline** untuk membantu mahasiswa mengelola mata kuliah, memantau tenggat tugas, serta menandai tugas yang sudah melewati tenggat dan belum selesai (**Produk B**).

## Cara Menjalankan Proyek & Tes

Pastikan Flutter SDK sudah terpasang (`flutter --version`).

```bash
# 1. Pasang dependensi
flutter pub get

# 2. Jalankan tes otomatis
flutter test

# 3. Jalankan aplikasi di emulator / perangkat
flutter run
```

## Arsitektur (MVVM Berlapis)

Aplikasi menggunakan pola **MVVM** dengan pemisahan tanggung jawab:

- **View (`lib/views/`)**: Menampilkan state dari ViewModel (`loading`, `empty`, `loaded`, `error`) dan meneruskan aksi pengguna. Tidak berisi query SQL.
- **ViewModel (`lib/viewmodels/`)**: `CourseViewModel` dan `TaskViewModel` menggunakan `ChangeNotifier` (`provider`) untuk mengelola state daftar, filter, ringkasan, dan validasi.
- **Repository (`lib/repositories/study_repository.dart`)**: Menjembatani ViewModel dan lapisan data, termasuk pengecekan integritas relasi sebelum menghapus mata kuliah.
- **Data / SQLite (`lib/data/database_helper.dart`)**: Mengelola koneksi `sqflite`, aktivasi `PRAGMA foreign_keys = ON`, serta seluruh query SQL CRUD dan `JOIN`.

### Alur Data (Contoh: Menekan Tombol "Simpan Tugas")

```mermaid
flowchart TD
    A["TaskFormSheet (View)"] --> B["TaskViewModel.saveTask()"]
    B --> C{"Judul tugas valid?"}
    C -->|Tidak| D["Tampilkan pesan kesalahan"]
    C -->|Ya| E["SqliteStudyRepository.createTask()"]
    E --> F["DatabaseHelper.insertTask()"]
    F --> G["SQLite Database"]
    G --> H["TaskViewModel.loadTasks()"]
    H --> I["Memuat daftar dan ringkasan tugas"]
    I --> J["notifyListeners()"]
    J --> K["TasksScreen dan SummaryBar diperbarui"]
```

Ketika pengguna menekan tombol Simpan Tugas, data dari form diteruskan ke `TaskViewModel` untuk divalidasi. Jika judul tugas kosong, sistem akan menampilkan pesan kesalahan.

Jika data valid, ViewModel meneruskan data ke Repository untuk disimpan ke database SQLite. Setelah proses penyimpanan berhasil, `loadTasks()` akan memuat ulang data menggunakan `getAllTasks()` dan `getFilteredTasks()`.

Ringkasan tugas dihitung berdasarkan seluruh data, sehingga jumlah tugas tetap sesuai meskipun filter atau pencarian sedang digunakan. Selanjutnya, `notifyListeners()` memberi tahu Provider agar tampilan daftar tugas dan `SummaryBar` diperbarui.

## Skema Tabel SQLite & Relasi

Database lokal `tugas_kuliah.db` memiliki dua tabel berelasi dengan `PRAGMA foreign_keys = ON`:

1. **`courses`** (Data Induk)
   - `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
   - `code` (`TEXT NOT NULL UNIQUE`)
   - `name` (`TEXT NOT NULL`)
   - `lecturer` (`TEXT NOT NULL DEFAULT ''`)
   - `created_at` (`TEXT NOT NULL`)

2. **`tasks`** (Data Utama)
   - `id` (`INTEGER PRIMARY KEY AUTOINCREMENT`)
   - `course_id` (`INTEGER NOT NULL`, `FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE RESTRICT`)
   - `title` (`TEXT NOT NULL`)
   - `description` (`TEXT NOT NULL DEFAULT ''`)
   - `due_date` (`TEXT NOT NULL`)
   - `status` (`TEXT NOT NULL DEFAULT 'todo'`)
   - `created_at` (`TEXT NOT NULL`)

**Integritas Relasi:** Mata kuliah yang masih memiliki tugas terkait tidak dapat dihapus (`ON DELETE RESTRICT` + validasi di `SqliteStudyRepository.deleteCourse`) dan aplikasi menampilkan pesan kesalahan yang jelas kepada pengguna.

## Catatan Hasil Uji Manual

| Skenario Uji | Langkah | Hasil yang Diharapkan | Status |
|---|---|---|---|
| CRUD Mata Kuliah | Tambah, ubah, dan hapus mata kuliah kosong | Data tersimpan, berubah, dan terhapus dengan konfirmasi | Belum diuji |
| Integritas Relasi | Coba hapus mata kuliah yang masih punya tugas | Penghapusan ditolak dengan pesan error informatif | Belum diuji |
| CRUD Tugas | Tambah, filter/cari, ubah status, dan hapus tugas | Daftar & ringkasan terbarui sesuai aksi | Belum diuji |
| Penanda Terlambat | Buat tugas dengan tenggat kemarin & status `Belum Mulai` | Muncul penanda `Terlambat` dan terhitung di ringkasan | Belum diuji |
| Persistensi | Tutup paksa aplikasi lalu buka kembali | Seluruh data mata kuliah dan tugas tetap tampil | Belum diuji |
| Mode Pesawat | Aktifkan mode pesawat, buka aplikasi, lakukan CRUD | Semua fitur berjalan normal tanpa koneksi internet | Belum diuji |