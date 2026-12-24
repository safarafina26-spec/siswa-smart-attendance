# Design System — Siswa Smart Attendance

## 1. Filosofi Desain
Mengusung konsep **"Clean Academic Indigo & Emerald"**: tampilan modern, bersih, ramah bagi pelajar dan guru, dengan hierarki informasi yang jelas agar status kehadiran dan aksi utama (*Check-In*) langsung terlihat dalam satu pandangan.

## 2. Palet Warna

### Light Mode (Default)
| Token | Hex | Kegunaan |
| :--- | :--- | :--- |
| `primary` | `#4F46E5` | Warna utama (Indigo 600), tombol primer, tab aktif |
| `primaryLight` | `#EEF2FF` | Latar chip, badge info, highlight lembut |
| `primaryDark` | `#3730A3` | Gradien header, teks aksen kuat |
| `secondary` | `#10B981` | Status **Hadir**, Check-in berhasil, dalam radius GPS |
| `secondaryLight` | `#ECFDF5` | Latar badge Hadir |
| `warning` | `#F59E0B` | Status **Terlambat**, pengajuan **Menunggu** |
| `warningLight` | `#FFFBEB` | Latar badge Terlambat/Menunggu |
| `danger` | `#EF4444` | Status **Alpha**, **Ditolak**, di luar radius GPS |
| `dangerLight` | `#FEF2F2` | Latar badge Alpha/Ditolak |
| `info` | `#0EA5E9` | Status **Izin / Sakit / Dispensasi** |
| `infoLight` | `#F0F9FF` | Latar badge Izin |
| `background` | `#F8FAFC` | Latar belakang utama halaman |
| `surface` | `#FFFFFF` | Latar kartu, modal, bottom sheet |
| `textPrimary` | `#0F172A` | Judul dan teks utama |
| `textSecondary` | `#64748B` | Subjudul, label, metadata |
| `border` | `#E2E8F0` | Garis tepi kartu dan pemisah |

### Dark Mode
| Token | Hex | Kegunaan |
| :--- | :--- | :--- |
| `backgroundDark` | `#0B1120` | Latar belakang utama mode gelap |
| `surfaceDark` | `#1E293B` | Latar kartu dan navigasi mode gelap |
| `borderDark` | `#334155` | Garis tepi mode gelap |
| `textPrimaryDark` | `#F8FAFC` | Teks utama mode gelap |
| `textSecondaryDark` | `#94A3B8` | Teks sekunder mode gelap |

## 3. Tipografi
- **Font Family**: `Plus Jakarta Sans` (atau fallback sistem sans-serif modern yang bersih).
- **Skala Tipografi**:
  - `Display / Clock`: 28px–32px, Bold (`w700`), `tabular-nums`
  - `H1 / Page Title`: 20px–22px, Bold (`w700`)
  - `H2 / Section Title`: 16px, SemiBold (`w600`)
  - `Body`: 14px, Regular/Medium (`w400`/`w500`)
  - `Caption / Badge`: 11px–12px, SemiBold (`w600`)

## 4. Spasi, Radius & Elevasi
- **Padding Halaman**: `16px` – `20px` horizontal.
- **Jarak Antar Kartu**: `12px` – `16px`.
- **Border Radius**:
  - Kartu Hero / Banner: `20px`
  - Kartu Standar: `16px`
  - Tombol & Input Field: `12px`
  - Status Pill / Badge: `999px` (Full rounded)
- **Elevasi**: Menggunakan border halus `1px` (`#E2E8F0`) dipadukan bayangan lembut (`blurRadius: 12`, opacity `0.04`) agar tetap terasa ringan dan modern.

## 5. Ikonografi & Komponen Status
- Menggunakan Material Symbols / Rounded Icons (`Icons.*_rounded`) untuk kesan ramah dan konsisten.
- Setiap status kehadiran memiliki warna, ikon, dan label teks yang konsisten di seluruh aplikasi (Hadir = Hijau + `check_circle`, Terlambat = Kuning + `schedule`, Izin = Biru + `event_note`, Alpha = Merah + `cancel`).
