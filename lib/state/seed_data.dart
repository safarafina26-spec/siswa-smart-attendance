import '../models/attendance_model.dart';
import '../models/leave_request_model.dart';
import '../models/notification_model.dart';
import '../models/qr_session_model.dart';
import '../models/schedule_model.dart';
import '../models/user_model.dart';

/// Data awal (seed) untuk simulasi aplikasi Siswa Smart Attendance.
class SeedData {
  SeedData._();

  static const UserModel defaultStudent = UserModel(
    id: 'std-01',
    name: 'Ahmad Syafin',
    identifier: '20240108',
    role: UserRole.student,
    className: 'XII IPA 1',
    email: 'ahmad.syafin@sman1harapan.sch.id',
    phone: '0812-3456-7890',
  );

  static const UserModel defaultTeacher = UserModel(
    id: 'tch-01',
    name: 'Budi Santoso, S.Pd.',
    identifier: '198504122010011005',
    role: UserRole.teacher,
    className: 'Wali Kelas XII IPA 1',
    email: 'budi.santoso@sman1harapan.sch.id',
    phone: '0813-9876-5432',
  );

  static List<UserModel> initialStudents() => const [
        defaultStudent,
        UserModel(
          id: 'std-02',
          name: 'Nadia Putri',
          identifier: '20240109',
          role: UserRole.student,
          className: 'XII IPA 1',
          email: 'nadia.putri@sman1harapan.sch.id',
          phone: '0812-2233-4455',
        ),
        UserModel(
          id: 'std-03',
          name: 'Rizky Pratama',
          identifier: '20240110',
          role: UserRole.student,
          className: 'XII IPA 1',
          email: 'rizky.pratama@sman1harapan.sch.id',
          phone: '0812-5566-7788',
        ),
        UserModel(
          id: 'std-04',
          name: 'Dewi Lestari',
          identifier: '20240111',
          role: UserRole.student,
          className: 'XII IPA 1',
          email: 'dewi.lestari@sman1harapan.sch.id',
          phone: '0812-8899-0011',
        ),
        UserModel(
          id: 'std-05',
          name: 'Fajar Ramadhan',
          identifier: '20240112',
          role: UserRole.student,
          className: 'XII IPA 1',
          email: 'fajar.ramadhan@sman1harapan.sch.id',
          phone: '0813-1122-3344',
        ),
        UserModel(
          id: 'std-06',
          name: 'Siti Nurhaliza',
          identifier: '20240113',
          role: UserRole.student,
          className: 'XII IPA 1',
          email: 'siti.nurhaliza@sman1harapan.sch.id',
          phone: '0813-4455-6677',
        ),
      ];

  static List<AttendanceRecord> initialAttendanceRecords() {
    final now = DateTime.now();
    DateTime dayOffset(int days, int hour, int minute) {
      final d = now.subtract(Duration(days: days));
      return DateTime(d.year, d.month, d.day, hour, minute);
    }

    return [
      AttendanceRecord(
        id: 'att-1',
        studentId: 'std-01',
        studentName: 'Ahmad Syafin',
        date: dayOffset(1, 6, 58),
        checkInTime: dayOffset(1, 6, 58),
        checkOutTime: dayOffset(1, 15, 5),
        status: AttendanceStatus.hadir,
        method: AttendanceMethod.qr,
        locationName: 'Gerbang Utama SMAN 1 Harapan',
        distanceMeters: 18,
        note: 'Tepat waktu via QR Code Sesi Pagi',
      ),
      AttendanceRecord(
        id: 'att-2',
        studentId: 'std-01',
        studentName: 'Ahmad Syafin',
        date: dayOffset(2, 7, 22),
        checkInTime: dayOffset(2, 7, 22),
        checkOutTime: dayOffset(2, 15, 10),
        status: AttendanceStatus.terlambat,
        method: AttendanceMethod.gps,
        locationName: 'Area Sekolah SMAN 1 Harapan',
        distanceMeters: 42,
        note: 'Terlambat 7 menit (hujan deras)',
      ),
      AttendanceRecord(
        id: 'att-3',
        studentId: 'std-01',
        studentName: 'Ahmad Syafin',
        date: dayOffset(3, 7, 4),
        checkInTime: dayOffset(3, 7, 4),
        checkOutTime: dayOffset(3, 15, 0),
        status: AttendanceStatus.hadir,
        method: AttendanceMethod.selfie,
        locationName: 'Kelas XII IPA 1',
        distanceMeters: 15,
        note: 'Verifikasi Selfie berhasil',
      ),
      AttendanceRecord(
        id: 'att-4',
        studentId: 'std-01',
        studentName: 'Ahmad Syafin',
        date: dayOffset(4, 7, 0),
        status: AttendanceStatus.sakit,
        method: AttendanceMethod.manual,
        locationName: 'Izin Disetujui Wali Kelas',
        note: 'Demam tinggi (Surat Dokter terlampir)',
      ),
      AttendanceRecord(
        id: 'att-5',
        studentId: 'std-01',
        studentName: 'Ahmad Syafin',
        date: dayOffset(5, 6, 55),
        checkInTime: dayOffset(5, 6, 55),
        checkOutTime: dayOffset(5, 15, 2),
        status: AttendanceStatus.hadir,
        method: AttendanceMethod.qr,
        locationName: 'Gerbang Utama SMAN 1 Harapan',
        distanceMeters: 12,
        note: 'Hadir tepat waktu',
      ),
      // Catatan siswa lain untuk hari ini (Dashboard Guru)
      AttendanceRecord(
        id: 'att-t2',
        studentId: 'std-02',
        studentName: 'Nadia Putri',
        date: now,
        status: AttendanceStatus.izin,
        method: AttendanceMethod.manual,
        locationName: 'Pengajuan Izin',
        note: 'Menunggu persetujuan wali kelas',
      ),
      AttendanceRecord(
        id: 'att-t3',
        studentId: 'std-03',
        studentName: 'Rizky Pratama',
        date: now,
        checkInTime: DateTime(now.year, now.month, now.day, 7, 21),
        status: AttendanceStatus.terlambat,
        method: AttendanceMethod.qr,
        locationName: 'Gerbang Utama SMAN 1 Harapan',
        distanceMeters: 20,
        note: 'Terlambat 6 menit',
      ),
      AttendanceRecord(
        id: 'att-t4',
        studentId: 'std-04',
        studentName: 'Dewi Lestari',
        date: now,
        checkInTime: DateTime(now.year, now.month, now.day, 6, 52),
        status: AttendanceStatus.hadir,
        method: AttendanceMethod.gps,
        locationName: 'Area Sekolah SMAN 1 Harapan',
        distanceMeters: 25,
        note: 'Hadir lebih awal',
      ),
      AttendanceRecord(
        id: 'att-t5',
        studentId: 'std-05',
        studentName: 'Fajar Ramadhan',
        date: now,
        checkInTime: DateTime(now.year, now.month, now.day, 7, 3),
        status: AttendanceStatus.hadir,
        method: AttendanceMethod.selfie,
        locationName: 'Kelas XII IPA 1',
        distanceMeters: 14,
        note: 'Selfie terverifikasi',
      ),
    ];
  }

  static List<ScheduleItem> initialSchedules() => const [
        ScheduleItem(
          id: 'sch-1',
          dayIndex: 1,
          subject: 'Matematika Wajib',
          teacherName: 'Budi Santoso, S.Pd.',
          room: 'Ruang XII IPA 1',
          startTime: '07:00',
          endTime: '08:30',
          sessionStatus: ScheduleSessionStatus.completed,
          isAttended: true,
        ),
        ScheduleItem(
          id: 'sch-2',
          dayIndex: 1,
          subject: 'Fisika Terapan',
          teacherName: 'Dra. Siti Aminah',
          room: 'Lab Fisika',
          startTime: '08:30',
          endTime: '10:00',
          sessionStatus: ScheduleSessionStatus.ongoing,
        ),
        ScheduleItem(
          id: 'sch-3',
          dayIndex: 1,
          subject: 'Bahasa Inggris',
          teacherName: 'Rina Wijaya, M.Pd.',
          room: 'Ruang XII IPA 1',
          startTime: '10:15',
          endTime: '11:45',
          sessionStatus: ScheduleSessionStatus.upcoming,
        ),
        ScheduleItem(
          id: 'sch-4',
          dayIndex: 2,
          subject: 'Kimia Analitik',
          teacherName: 'Drs. Hendra Gunawan',
          room: 'Lab Kimia',
          startTime: '07:00',
          endTime: '08:30',
          sessionStatus: ScheduleSessionStatus.upcoming,
        ),
        ScheduleItem(
          id: 'sch-5',
          dayIndex: 2,
          subject: 'Pendidikan Pancasila',
          teacherName: 'Agus Salim, S.Pd.',
          room: 'Ruang XII IPA 1',
          startTime: '08:30',
          endTime: '10:00',
          sessionStatus: ScheduleSessionStatus.upcoming,
        ),
        ScheduleItem(
          id: 'sch-6',
          dayIndex: 3,
          subject: 'Biologi Molekuler',
          teacherName: 'Lestari Putri, M.Si.',
          room: 'Lab Biologi',
          startTime: '07:00',
          endTime: '08:30',
          sessionStatus: ScheduleSessionStatus.upcoming,
        ),
        ScheduleItem(
          id: 'sch-7',
          dayIndex: 3,
          subject: 'Bahasa Indonesia',
          teacherName: 'Dewi Anggraini, S.Pd.',
          room: 'Ruang XII IPA 1',
          startTime: '09:00',
          endTime: '10:30',
          sessionStatus: ScheduleSessionStatus.upcoming,
        ),
        ScheduleItem(
          id: 'sch-8',
          dayIndex: 4,
          subject: 'Informatika & AI',
          teacherName: 'Raka Pratama, S.Kom.',
          room: 'Lab Komputer 1',
          startTime: '07:00',
          endTime: '09:00',
          sessionStatus: ScheduleSessionStatus.ongoing,
        ),
        ScheduleItem(
          id: 'sch-9',
          dayIndex: 4,
          subject: 'Matematika Peminatan',
          teacherName: 'Budi Santoso, S.Pd.',
          room: 'Ruang XII IPA 1',
          startTime: '09:15',
          endTime: '11:00',
          sessionStatus: ScheduleSessionStatus.upcoming,
        ),
        ScheduleItem(
          id: 'sch-10',
          dayIndex: 5,
          subject: 'Pendidikan Agama',
          teacherName: 'Ust. Ahmad Fauzi, M.Ag.',
          room: 'Ruang XII IPA 1',
          startTime: '07:00',
          endTime: '08:30',
          sessionStatus: ScheduleSessionStatus.upcoming,
        ),
        ScheduleItem(
          id: 'sch-11',
          dayIndex: 6,
          subject: 'Ekstrakurikuler & Pramuka',
          teacherName: 'Pembina OSIS',
          room: 'Lapangan Utama',
          startTime: '07:30',
          endTime: '10:00',
          sessionStatus: ScheduleSessionStatus.upcoming,
        ),
      ];

  static List<LeaveRequest> initialLeaveRequests() {
    final now = DateTime.now();
    return [
      LeaveRequest(
        id: 'lv-1',
        studentId: 'std-01',
        studentName: 'Ahmad Syafin',
        className: 'XII IPA 1',
        type: LeaveType.sakit,
        startDate: now.subtract(const Duration(days: 4)),
        endDate: now.subtract(const Duration(days: 4)),
        reason: 'Demam tinggi dan istirahat sesuai anjuran dokter.',
        attachmentName: 'surat_dokter_ahmad.jpg',
        status: LeaveStatus.approved,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      LeaveRequest(
        id: 'lv-2',
        studentId: 'std-02',
        studentName: 'Nadia Putri',
        className: 'XII IPA 1',
        type: LeaveType.izin,
        startDate: now,
        endDate: now,
        reason: 'Menghadiri acara keluarga penting di luar kota.',
        attachmentName: 'surat_izin_ortu.pdf',
        status: LeaveStatus.pending,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      LeaveRequest(
        id: 'lv-3',
        studentId: 'std-03',
        studentName: 'Rizky Pratama',
        className: 'XII IPA 1',
        type: LeaveType.dispensasi,
        startDate: now,
        endDate: now.add(const Duration(days: 1)),
        reason: 'Mengikuti seleksi Olimpiade Sains Nasional tingkat Kota.',
        attachmentName: 'surat_tugas_osn.pdf',
        status: LeaveStatus.pending,
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
    ];
  }

  static QrSession initialQrSession() {
    return QrSession(
      code: 'SSA-8492',
      title: 'Absensi Harian XII IPA 1',
      createdBy: 'Budi Santoso, S.Pd.',
      expiresAt: DateTime.now().add(const Duration(minutes: 15)),
    );
  }

  static List<AppNotification> initialNotifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'ntf-1',
        title: 'Sesi Absensi Pagi Dibuka',
        body: 'Silakan lakukan Check-In sebelum pukul 07:15 WIB menggunakan QR Code, GPS, atau Selfie.',
        category: NotificationCategory.attendance,
        createdAt: now.subtract(const Duration(minutes: 45)),
      ),
      AppNotification(
        id: 'ntf-2',
        title: 'Pengajuan Sakit Disetujui',
        body: 'Wali kelas telah menyetujui pengajuan sakit Anda dengan lampiran surat dokter.',
        category: NotificationCategory.leave,
        createdAt: now.subtract(const Duration(days: 4)),
        isRead: true,
      ),
      AppNotification(
        id: 'ntf-3',
        title: 'Pengumuman Ujian Akhir Semester',
        body: 'Persiapkan kartu peserta ujian dan pastikan minimal kehadiran di atas 85%.',
        category: NotificationCategory.announcement,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }
}
