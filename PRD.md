# PRD — Siswa Smart Attendance

## 1. Ringkasan Produk
**Siswa Smart Attendance** adalah aplikasi mobile absensi siswa berbasis Flutter yang dirancang untuk sekolah (SMA/SMK/MA) guna mendigitalisasi proses pencatatan kehadiran secara akurat, cepat, dan transparan. Aplikasi mendukung dua peran utama (**Siswa** dan **Guru / Admin**) dengan seluruh fitur yang saling terintegrasi secara real-time.

## 2. Tujuan & Sasaran
- Menggantikan absensi manual kertas menjadi absensi digital multi-metode (**QR Code Dinamis**, **GPS Geofencing**, dan **Selfie/Foto**).
- Memberikan transparansi kehadiran bagi siswa, wali kelas, dan admin sekolah.
- Mempercepat proses pengajuan dan persetujuan **Izin / Sakit / Dispensasi**.
- Menyediakan statistik dan rekapitulasi kehadiran yang rapi dan mudah dipantau.

## 3. Peran Pengguna (User Personas)
1. **Siswa** (Contoh: *Ahmad Syafin — XII IPA 1, NIS: 20240108*)
   - Melakukan absensi masuk (Check-in) dan pulang (Check-out).
   - Melihat jadwal pelajaran dan status kehadiran per mata pelajaran.
   - Mengajukan izin/sakit beserta alasan dan lampiran.
   - Memantau riwayat dan statistik kehadiran pribadi.
2. **Guru / Wali Kelas / Admin** (Contoh: *Budi Santoso, S.Pd. — Wali Kelas XII IPA 1*)
   - Membuat sesi QR Code dinamis untuk absensi kelas/harian.
   - Memantau status kehadiran seluruh siswa secara real-time.
   - Menyetujui atau menolak pengajuan izin/sakit siswa.
   - Mengelola data kelas, siswa, dan melihat rekap laporan kehadiran.

## 4. Kebutuhan Fungsional (Functional Requirements)

### FR-1: Autentikasi & Akses Peran
- Halaman masuk dengan pilihan cepat **Masuk sebagai Siswa** atau **Masuk sebagai Guru/Admin**, serta form login standar (NIS/NIP & Kata Sandi).
- Fitur **Ganti Peran Cepat** di menu Profil agar penguji/pengguna dapat mengakses seluruh fitur Siswa maupun Guru tanpa hambatan.

### FR-2: Beranda (Dashboard) Siswa
- Menampilkan sapaan personal, tanggal & jam real-time, serta kelas aktif.
- Kartu **Status Kehadiran Hari Ini** (Belum Absen, Hadir, Terlambat, Sudah Pulang, atau Izin/Sakit) beserta tombol aksi cepat **Absen Sekarang / Check-Out**.
- Ringkasan statistik bulan berjalan: **Hadir**, **Terlambat**, **Izin/Sakit**, **Alpha**, dan persentase kehadiran + *attendance streak*.
- Daftar **Jadwal Pelajaran Hari Ini** dengan indikator status (Berlangsung, Selesai, Mendatang).
- Panel **Notifikasi & Pengumuman Sekolah**.

### FR-3: Absensi Cerdas Multi-Metode (Check-In & Check-Out)
1. **QR Code Dinamis**:
   - Simulasi pemindaian kamera QR & input kode sesi manual.
   - Validasi kode sesi yang dibuat oleh Guru (atau kode demo aktif hari ini).
2. **GPS Geofencing**:
   - Menampilkan koordinat lokasi simulasi, nama titik lokasi (Area Sekolah), dan jarak terhadap pusat sekolah (radius maksimal 100 meter).
   - Indikator visual **Dalam Radius Sekolah** vs **Di Luar Radius** (dengan simulasi toggle lokasi untuk pengujian).
3. **Selfie / Bukti Foto**:
   - Simulasi kamera depan untuk mengambil foto kehadiran dengan timestamp & watermark lokasi.
- Otomatis mendeteksi status **Hadir** (<= 07:15) atau **Terlambat** (> 07:15) saat Check-in, serta mencatat waktu Check-out saat pulang.

### FR-4: Jadwal Pelajaran & Kehadiran Mapel
- Tab pilihan hari (**Senin – Sabtu**).
- Daftar mata pelajaran lengkap dengan jam, nama guru, ruang kelas, dan status kehadiran sesi tersebut.

### FR-5: Pengajuan Izin & Sakit
- Form pengajuan: Jenis (**Sakit**, **Izin**, **Dispensasi**), Rentang Tanggal, Keterangan/Alasan, dan Lampiran Bukti (simulasi unggah file/foto surat).
- Daftar riwayat pengajuan dengan badge status: **Menunggu**, **Disetujui**, **Ditolak**.

### FR-6: Riwayat & Statistik Kehadiran
- Ringkasan grafik batang/persentase kehadiran bulanan.
- Filter riwayat berdasarkan status (**Semua**, **Hadir**, **Terlambat**, **Izin/Sakit**, **Alpha**).
- Detail setiap catatan absensi (waktu masuk, waktu pulang, metode, jarak GPS, catatan).

### FR-7: Mode Guru / Admin
- **Dashboard Guru**: Ringkasan kehadiran kelas hari ini (total siswa, hadir, terlambat, izin, belum absen) dan daftar siswa yang dapat dicari/difilter.
- **Generator QR Sesi**: Membuat QR Code sesi absensi (Harian atau Mata Pelajaran tertentu) dengan kode token unik dan timer masa berlaku.
- **Approval Izin/Sakit**: Meninjau pengajuan izin siswa dengan aksi **Setujui** atau **Tolak** (yang otomatis memperbarui data absensi).
- **Kelola Siswa & Rekap**: Menambah/melihat data siswa per kelas serta melihat rekap kehadiran kelas.

### FR-8: Profil & Pengaturan
- Informasi akun lengkap (NIS/NIP, Kelas/Jabatan, Email, No. HP).
- Pengaturan: **Mode Gelap (Dark Mode)**, **Pengingat Absensi**, **Ganti Peran**, dan **Keluar**.

## 5. Kebutuhan Non-Fungsional
- **Arsitektur Rapi**: Struktur folder berbasis fitur (`core`, `models`, `state`, `screens`, `widgets`) yang bersih dan mudah dikembangkan.
- **Responsif**: Tampilan optimal untuk ukuran layar mobile portrait maupun tablet/desktop preview.
- **Performa & Aksesibilitas**: Seluruh fitur dapat diakses langsung dari navigasi utama tanpa jalan buntu (*dead-end screens*).
