# UI Specification — Siswa Smart Attendance

## 1. Peta Navigasi Aplikasi

Aplikasi memiliki **2 Shell Navigasi** berdasarkan peran yang aktif, serta **Halaman Autentikasi** di awal:

### A. Halaman Autentikasi (`LoginScreen`)
- Logo & nama aplikasi **Siswa Smart Attendance**.
- Form login (NIS/NIP & Password).
- **Tombol Akses Cepat Demo**:
  - *Masuk sebagai Siswa (Ahmad Syafin)*
  - *Masuk sebagai Guru / Admin (Budi Santoso, S.Pd.)*

### B. Shell Siswa (`StudentShell` — 5 Tab Bottom Navigation)
1. **Beranda** (`StudentHomeScreen`)
   - Header profil + tombol Notifikasi (badge jumlah belum dibaca) + tombol Pintasan Izin.
   - Kartu Hero Status Hari Ini + Jam Live + Tombol **Check-In / Check-Out**.
   - Grid 4 metrik statistik (Hadir, Terlambat, Izin/Sakit, Alpha) + Streak.
   - Aksi Cepat: *Scan QR*, *Ajukan Izin*, *Jadwal Hari Ini*, *Rekap Bulanan*.
   - Jadwal Pelajaran Hari Ini (ringkas) + Pengumuman Sekolah.
2. **Jadwal** (`ScheduleScreen`)
   - Pemilih hari horizontal (Senin – Sabtu).
   - Kartu tiap mata pelajaran: Jam, Nama Mapel, Guru, Ruang, Status Kehadiran.
3. **Absen** (`AttendanceScreen` — Tab Tengah Menonjol)
   - Kartu status lokasi & waktu saat ini.
   - 3 Tab Metode Absensi:
     - **QR Code**: Frame pemindai + input kode sesi + tombol simulasi scan kode aktif.
     - **GPS Lokasi**: Peta/radar simulasi radius sekolah (`<= 100m`), toggle uji dalam/luar radius, tombol Check-In/Out.
     - **Selfie**: Bingkai kamera simulasi + tombol ambil foto + pratinjau hasil foto + tombol kirim absensi.
4. **Riwayat** (`HistoryScreen`)
   - Kartu persentase kehadiran bulanan + grafik batang mingguan.
   - Filter chip status (*Semua*, *Hadir*, *Terlambat*, *Izin/Sakit*, *Alpha*).
   - Daftar riwayat absensi harian (tap untuk melihat detail modal).
5. **Profil** (`ProfileScreen`)
   - Kartu identitas siswa, statistik singkat, toggle Dark Mode, pengingat notifikasi, tombol **Beralih ke Mode Guru**, dan **Keluar**.

*Sub-halaman yang dapat diakses dari Beranda / Profil*:
- **Pengajuan Izin & Sakit** (`LeaveRequestScreen`): Form pengajuan baru + daftar riwayat pengajuan & statusnya.
- **Notifikasi** (`NotificationsScreen`): Daftar pengumuman sekolah & update status izin.

### C. Shell Guru / Admin (`TeacherShell` — 4 Tab Bottom Navigation)
1. **Dashboard** (`TeacherDashboardScreen`)
   - Ringkasan kehadiran kelas hari ini (Hadir, Terlambat, Izin, Belum Absen).
   - Pencarian & daftar status siswa hari ini secara real-time.
   - Aksi cepat: *Buat QR Sesi*, *Tinjau Izin*, *Tambah Siswa*.
2. **QR Sesi** (`QrGeneratorScreen`)
   - Pilih jenis sesi (Absen Harian / Mata Pelajaran) dan durasi aktif.
   - Tampilan QR Code besar + kode token 6 karakter + timer hitung mundur + tombol Salin Kode / Reset Sesi.
3. **Approval** (`TeacherApprovalScreen`)
   - Filter status (*Menunggu*, *Disetujui*, *Ditolak*).
   - Kartu pengajuan izin siswa dengan tombol **Setujui** dan **Tolak**.
4. **Kelas & Profil** (`TeacherClassScreen` & `ProfileScreen` terintegrasi / akses via tab)
   - Kelola daftar siswa, tambah siswa baru, ekspor ringkasan rekap, serta pengaturan & tombol **Beralih ke Mode Siswa**.

## 2. Prinsip Keteraksesan Fitur
- **Zero Dead-End**: Setiap tombol, kartu aksi cepat, tab, dan menu memiliki fungsi nyata yang mengubah state aplikasi atau membuka halaman/modal terkait.
- **Feedback Instan**: Setiap aksi (Check-in, Check-out, Ajukan Izin, Setujui/Tolak Izin, Buat QR, Tambah Siswa) menampilkan `SnackBar` atau dialog konfirmasi dan langsung memperbarui UI di seluruh tab terkait.
