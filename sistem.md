# System Architecture — Siswa Smart Attendance

## 1. Arsitektur & Struktur Folder (`lib/`)
Aplikasi menggunakan pendekatan **Feature-First & Clean State Management** menggunakan `ChangeNotifier` bawaan Flutter (`InheritedNotifier` / `AppStateScope`) sehingga ringan, minim dependensi eksternal yang rentan error build, dan sangat terstruktur:

```text
lib/
├── main.dart                         # Entry point & Theme/State root
├── core/
│   ├── theme/
│   │   └── app_theme.dart            # Light & Dark ThemeData, palet warna, tipografi
│   ├── constants/
│   │   └── app_constants.dart        # Konstanta sekolah, jam masuk, radius GPS
│   └── utils/
│       └── date_formatter.dart       # Helper format tanggal & jam Indonesia
├── models/
│   ├── user_model.dart               # Model Siswa & Guru/Admin (UserRole)
│   ├── attendance_model.dart         # Model catatan absensi (AttendanceRecord, Status, Method)
│   ├── schedule_model.dart           # Model jadwal pelajaran (ScheduleItem)
│   ├── leave_request_model.dart      # Model pengajuan izin/sakit (LeaveRequest, LeaveStatus)
│   ├── qr_session_model.dart         # Model sesi QR dinamis guru (QrSession)
│   └── notification_model.dart       # Model notifikasi & pengumuman (AppNotification)
├── state/
│   ├── app_state.dart                # Central ChangeNotifier (auth, absensi, izin, QR, kelas, tema)
│   └── seed_data.dart                # Data awal realistis untuk Siswa, Guru, Jadwal, & Riwayat
├── widgets/
│   ├── status_badge.dart             # Badge status kehadiran & izin yang konsisten
│   ├── stat_card.dart                # Kartu metrik statistik
│   ├── qr_matrix_view.dart           # Widget renderer QR Code deterministik tanpa dependensi berat
│   └── attendance_detail_sheet.dart  # Bottom sheet detail catatan absensi
└── screens/
    ├── auth/
    │   └── login_screen.dart         # Halaman login & pilihan peran cepat
    ├── shared/
    │   ├── notifications_screen.dart # Halaman notifikasi & pengumuman
    │   └── profile_screen.dart       # Halaman profil, tema, ganti peran, keluar
    ├── student/
    │   ├── student_shell.dart        # BottomNav 5 tab untuk Siswa
    │   ├── student_home_screen.dart  # Dashboard Siswa
    │   ├── attendance_screen.dart    # Absensi QR, GPS, & Selfie
    │   ├── schedule_screen.dart      # Jadwal pelajaran Senin-Sabtu
    │   ├── leave_request_screen.dart # Pengajuan Izin/Sakit
    │   └── history_screen.dart       # Riwayat & Grafik Kehadiran
    └── teacher/
        ├── teacher_shell.dart        # BottomNav 4 tab untuk Guru/Admin
        ├── teacher_dashboard_screen.dart # Monitoring kehadiran kelas real-time
        ├── qr_generator_screen.dart  # Generator QR Sesi Dinamis
        ├── teacher_approval_screen.dart # Persetujuan Izin/Sakit
        └── teacher_class_screen.dart # Kelola Siswa, Rekap Kelas & Pengaturan
```

## 2. Model Data Utama
- **UserModel**: `id`, `name`, `identifier` (NIS/NIP), `role` (`student` | `teacher`), `className`, `email`, `phone`.
- **AttendanceRecord**: `id`, `studentId`, `studentName`, `date`, `checkInTime`, `checkOutTime`, `status` (`hadir` | `terlambat` | `izin` | `sakit` | `alpha`), `method` (`qr` | `gps` | `selfie` | `manual`), `locationName`, `distanceMeters`, `note`.
- **ScheduleItem**: `id`, `dayIndex` (1–6), `subject`, `teacherName`, `room`, `startTime`, `endTime`, `attendanceStatus`.
- **LeaveRequest**: `id`, `studentId`, `studentName`, `className`, `type` (`sakit` | `izin` | `dispensasi`), `startDate`, `endDate`, `reason`, `attachmentName`, `status` (`pending` | `approved` | `rejected`), `createdAt`.
- **QrSession**: `code`, `title`, `createdBy`, `expiresAt`, `isActive`.

## 3. Aturan Bisnis & Integrasi State
1. **Validasi Check-In**:
   - Metode **QR**: Kode input harus cocok dengan `activeQrSession.code` yang masih aktif (belum kedaluwarsa).
   - Metode **GPS**: Jarak harus `<= 100` meter dari titik koordinat sekolah.
   - Metode **Selfie**: Wajib mengambil simulasi foto sebelum mengirim.
   - Waktu Check-In: Jika sebelum/tepat `07:15` berstatus **Hadir**, jika lewat berstatus **Terlambat** (dapat diuji juga via toggle/simulasi).
2. **Validasi Check-Out**:
   - Hanya dapat dilakukan jika siswa sudah melakukan Check-In pada hari yang sama dan belum Check-Out.
3. **Sinkronisasi Approval Izin**:
   - Ketika Guru menekan **Setujui** pada `LeaveRequest`, status pengajuan berubah menjadi `approved`, notifikasi baru dikirim ke siswa, dan catatan kehadiran hari tersebut tercatat sebagai `izin`/`sakit`.
   - Ketika Guru menekan **Tolak**, status menjadi `rejected` dan notifikasi dikirim ke siswa.
4. **Sinkronisasi Sesi QR**:
   - QR yang dibuat Guru di `QrGeneratorScreen` langsung aktif di `AppState`, sehingga jika pengguna beralih ke mode Siswa dan melakukan absen QR dengan kode tersebut, sistem langsung memvalidasinya.
