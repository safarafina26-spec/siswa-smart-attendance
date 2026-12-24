import 'dart:math';

import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/date_formatter.dart';
import '../models/attendance_model.dart';
import '../models/leave_request_model.dart';
import '../models/notification_model.dart';
import '../models/qr_session_model.dart';
import '../models/schedule_model.dart';
import '../models/user_model.dart';
import 'seed_data.dart';

/// Hasil aksi check-in / check-out agar UI menampilkan feedback yang tepat.
class ActionResult {
  const ActionResult({required this.success, required this.message});

  final bool success;
  final String message;
}

/// Central state management untuk seluruh aplikasi Siswa Smart Attendance.
class AppState extends ChangeNotifier {
  AppState() {
    _students = SeedData.initialStudents();
    _records = SeedData.initialAttendanceRecords();
    _schedules = SeedData.initialSchedules();
    _leaveRequests = SeedData.initialLeaveRequests();
    _activeQrSession = SeedData.initialQrSession();
    _notifications = SeedData.initialNotifications();
  }

  UserModel? _currentUser;
  bool _isDarkMode = false;
  bool _reminderEnabled = true;
  bool _simulateInRadius = true;
  bool _simulateLateTime = false;

  late List<UserModel> _students;
  late List<AttendanceRecord> _records;
  late List<ScheduleItem> _schedules;
  late List<LeaveRequest> _leaveRequests;
  late QrSession _activeQrSession;
  late List<AppNotification> _notifications;

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isTeacher => _currentUser?.role == UserRole.teacher;
  bool get isDarkMode => _isDarkMode;
  bool get reminderEnabled => _reminderEnabled;
  bool get simulateInRadius => _simulateInRadius;
  bool get simulateLateTime => _simulateLateTime;

  List<UserModel> get students => List.unmodifiable(_students);
  List<AttendanceRecord> get allRecords => List.unmodifiable(_records);
  List<ScheduleItem> get schedules => List.unmodifiable(_schedules);
  List<LeaveRequest> get leaveRequests => List.unmodifiable(_leaveRequests);
  QrSession get activeQrSession => _activeQrSession;
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  double get simulatedDistanceMeters => _simulateInRadius ? 22.5 : 240.0;

  /// Catatan absensi milik siswa yang sedang login (atau defaultStudent).
  List<AttendanceRecord> get studentRecords {
    final targetId =
        isTeacher ? SeedData.defaultStudent.id : (_currentUser?.id ?? SeedData.defaultStudent.id);
    final list = _records.where((r) => r.studentId == targetId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  /// Catatan absensi siswa hari ini jika sudah ada.
  AttendanceRecord? get todayStudentRecord {
    final now = DateTime.now();
    final targetId =
        isTeacher ? SeedData.defaultStudent.id : (_currentUser?.id ?? SeedData.defaultStudent.id);
    for (final record in _records) {
      if (record.studentId == targetId && DateFormatter.isSameDay(record.date, now)) {
        return record;
      }
    }
    return null;
  }

  /// Ringkasan statistik kehadiran siswa.
  Map<String, int> get studentStats {
    final list = studentRecords;
    int hadir = 0;
    int terlambat = 0;
    int izinSakit = 0;
    int alpha = 0;

    for (final r in list) {
      switch (r.status) {
        case AttendanceStatus.hadir:
          hadir++;
          break;
        case AttendanceStatus.terlambat:
          terlambat++;
          break;
        case AttendanceStatus.izin:
        case AttendanceStatus.sakit:
          izinSakit++;
          break;
        case AttendanceStatus.alpha:
          alpha++;
          break;
      }
    }
    return {
      'hadir': hadir,
      'terlambat': terlambat,
      'izinSakit': izinSakit,
      'alpha': alpha,
      'total': list.length,
    };
  }

  int get attendancePercentage {
    final stats = studentStats;
    final total = stats['total'] ?? 0;
    if (total == 0) return 100;
    final present = (stats['hadir'] ?? 0) + (stats['terlambat'] ?? 0);
    return ((present / total) * 100).round();
  }

  void loginAsStudent() {
    _currentUser = SeedData.defaultStudent;
    notifyListeners();
  }

  void loginAsTeacher() {
    _currentUser = SeedData.defaultTeacher;
    notifyListeners();
  }

  ActionResult loginWithCredentials(String identifier, String password) {
    final cleanId = identifier.trim();
    if (cleanId.isEmpty || password.trim().isEmpty) {
      return const ActionResult(
        success: false,
        message: 'NIS/NIP dan kata sandi wajib diisi.',
      );
    }

    if (cleanId == SeedData.defaultTeacher.identifier ||
        cleanId.toLowerCase().contains('guru') ||
        cleanId.toLowerCase().contains('admin')) {
      loginAsTeacher();
      return const ActionResult(
        success: true,
        message: 'Berhasil masuk sebagai Guru / Admin.',
      );
    }

    final matched = _students.where((s) => s.identifier == cleanId).toList();
    _currentUser = matched.isNotEmpty ? matched.first : SeedData.defaultStudent;
    notifyListeners();
    return ActionResult(
      success: true,
      message: 'Selamat datang, ${_currentUser!.name}!',
    );
  }

  void switchRole() {
    if (isTeacher) {
      loginAsStudent();
    } else {
      loginAsTeacher();
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  void toggleDarkMode(bool value) {
    _isDarkMode = value;
    notifyListeners();
  }

  void toggleReminder(bool value) {
    _reminderEnabled = value;
    notifyListeners();
  }

  void toggleSimulatedRadius() {
    _simulateInRadius = !_simulateInRadius;
    notifyListeners();
  }

  void toggleSimulatedLateTime(bool value) {
    _simulateLateTime = value;
    notifyListeners();
  }

  /// Proses Check-In atau Check-Out siswa.
  ActionResult performAttendance({
    required AttendanceMethod method,
    String? qrCodeInput,
    bool selfieTaken = false,
  }) {
    final user = _currentUser ?? SeedData.defaultStudent;
    final now = DateTime.now();
    final existing = todayStudentRecord;

    if (existing != null && existing.checkOutTime != null) {
      return const ActionResult(
        success: false,
        message: 'Absensi masuk & pulang hari ini sudah lengkap.',
      );
    }

    if (method == AttendanceMethod.qr) {
      final code = (qrCodeInput ?? '').trim().toUpperCase();
      if (code.isEmpty) {
        return const ActionResult(
          success: false,
          message: 'Masukkan atau pindai kode sesi QR terlebih dahulu.',
        );
      }
      if (!_activeQrSession.isValid) {
        return const ActionResult(
          success: false,
          message: 'Sesi QR sudah kedaluwarsa. Minta guru membuat QR baru.',
        );
      }
      if (code != _activeQrSession.code.toUpperCase()) {
        return ActionResult(
          success: false,
          message:
              'Kode QR tidak cocok. Kode aktif saat ini: ${_activeQrSession.code}',
        );
      }
    }

    if (method == AttendanceMethod.gps && !_simulateInRadius) {
      return const ActionResult(
        success: false,
        message:
            'Anda berada di luar radius sekolah (${AppConstants.maxGpsRadiusMeters.toInt()}m).',
      );
    }

    if (method == AttendanceMethod.selfie && !selfieTaken) {
      return const ActionResult(
        success: false,
        message: 'Silakan ambil foto selfie terlebih dahulu.',
      );
    }

    // Jika sudah Check-In, lakukan Check-Out.
    if (existing != null && existing.checkInTime != null) {
      final index = _records.indexWhere((r) => r.id == existing.id);
      if (index != -1) {
        _records[index] = existing.copyWith(
          checkOutTime: now,
          note: '${existing.note ?? ''} • Pulang via ${method.label}',
        );
        _addNotification(
          title: 'Check-Out Berhasil',
          body:
              'Anda tercatat pulang pada ${DateFormatter.formatTime(now)} WIB via ${method.label}.',
          category: NotificationCategory.attendance,
        );
        notifyListeners();
        return ActionResult(
          success: true,
          message:
              'Check-Out pulang berhasil pukul ${DateFormatter.formatTime(now)} WIB!',
        );
      }
    }

    // Check-In baru.
    final checkTime = _simulateLateTime
        ? DateTime(now.year, now.month, now.day, 7, 25)
        : DateTime(now.year, now.month, now.day, 7, 5);
    final isLate = checkTime.hour > AppConstants.checkInLimitHour ||
        (checkTime.hour == AppConstants.checkInLimitHour &&
            checkTime.minute > AppConstants.checkInLimitMinute);
    final status = isLate ? AttendanceStatus.terlambat : AttendanceStatus.hadir;

    final newRecord = AttendanceRecord(
      id: 'att-${now.millisecondsSinceEpoch}',
      studentId: user.id,
      studentName: user.name,
      date: now,
      checkInTime: checkTime,
      status: status,
      method: method,
      locationName: AppConstants.schoolName,
      distanceMeters: simulatedDistanceMeters,
      note: 'Check-in ${status.label} via ${method.label}',
    );

    _records.insert(0, newRecord);
    _addNotification(
      title: 'Check-In ${status.label}',
      body:
          'Kehadiran tercatat pada ${DateFormatter.formatTime(checkTime)} WIB melalui ${method.label}.',
      category: NotificationCategory.attendance,
    );
    notifyListeners();

    return ActionResult(
      success: true,
      message:
          'Absensi ${status.label} berhasil dicatat (${DateFormatter.formatTime(checkTime)} WIB)!',
    );
  }

  /// Tandai kehadiran pada jadwal mata pelajaran tertentu.
  void markScheduleAttended(String scheduleId) {
    final idx = _schedules.indexWhere((s) => s.id == scheduleId);
    if (idx != -1) {
      _schedules[idx] = _schedules[idx].copyWith(isAttended: true);
      notifyListeners();
    }
  }

  /// Ajukan izin / sakit / dispensasi.
  ActionResult submitLeaveRequest({
    required LeaveType type,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
    required String attachmentName,
  }) {
    if (reason.trim().isEmpty) {
      return const ActionResult(
        success: false,
        message: 'Alasan pengajuan wajib diisi.',
      );
    }

    final user = _currentUser ?? SeedData.defaultStudent;
    final request = LeaveRequest(
      id: 'lv-${DateTime.now().millisecondsSinceEpoch}',
      studentId: user.id,
      studentName: user.name,
      className: user.className,
      type: type,
      startDate: startDate,
      endDate: endDate,
      reason: reason.trim(),
      attachmentName:
          attachmentName.isEmpty ? 'lampiran_surat.pdf' : attachmentName,
      status: LeaveStatus.pending,
      createdAt: DateTime.now(),
    );

    _leaveRequests.insert(0, request);
    _addNotification(
      title: 'Pengajuan ${type.label} Terkirim',
      body: 'Pengajuan Anda sedang menunggu tinjauan dari Wali Kelas.',
      category: NotificationCategory.leave,
    );
    notifyListeners();
    return ActionResult(
      success: true,
      message: 'Pengajuan ${type.label} berhasil dikirim!',
    );
  }

  /// Guru menyetujui atau menolak pengajuan izin.
  void decideLeaveRequest(String requestId, LeaveStatus decision) {
    final idx = _leaveRequests.indexWhere((l) => l.id == requestId);
    if (idx == -1) return;

    final req = _leaveRequests[idx];
    _leaveRequests[idx] = req.copyWith(status: decision);

    if (decision == LeaveStatus.approved) {
      final status = req.type == LeaveType.sakit
          ? AttendanceStatus.sakit
          : AttendanceStatus.izin;
      _records.removeWhere((r) =>
          r.studentId == req.studentId &&
          DateFormatter.isSameDay(r.date, req.startDate));
      _records.insert(
        0,
        AttendanceRecord(
          id: 'att-lv-${DateTime.now().millisecondsSinceEpoch}',
          studentId: req.studentId,
          studentName: req.studentName,
          date: req.startDate,
          status: status,
          method: AttendanceMethod.manual,
          locationName: 'Disetujui Wali Kelas',
          note: '${req.type.label}: ${req.reason}',
        ),
      );
    }

    _addNotification(
      title: 'Status Izin ${decision.label}',
      body:
          'Pengajuan ${req.type.label} atas nama ${req.studentName} telah ${decision.label.toLowerCase()}.',
      category: NotificationCategory.leave,
    );
    notifyListeners();
  }

  /// Guru membuat sesi QR Code baru.
  QrSession generateNewQrSession({
    required String title,
    required int durationMinutes,
  }) {
    final rand = Random();
    final digits = 1000 + rand.nextInt(9000);
    _activeQrSession = QrSession(
      code: 'SSA-$digits',
      title: title.trim().isEmpty ? 'Absensi Harian XII IPA 1' : title.trim(),
      createdBy: _currentUser?.name ?? SeedData.defaultTeacher.name,
      expiresAt: DateTime.now().add(Duration(minutes: durationMinutes)),
    );
    notifyListeners();
    return _activeQrSession;
  }

  /// Guru menambah siswa baru ke kelas.
  ActionResult addStudent({
    required String name,
    required String nis,
    required String className,
  }) {
    if (name.trim().isEmpty || nis.trim().isEmpty) {
      return const ActionResult(
        success: false,
        message: 'Nama dan NIS siswa wajib diisi.',
      );
    }
    final newStudent = UserModel(
      id: 'std-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      identifier: nis.trim(),
      role: UserRole.student,
      className: className.trim().isEmpty ? 'XII IPA 1' : className.trim(),
      email: '${nis.trim()}@sman1harapan.sch.id',
      phone: '0812-0000-0000',
    );
    _students.add(newStudent);
    notifyListeners();
    return ActionResult(
      success: true,
      message: 'Siswa ${newStudent.name} berhasil ditambahkan.',
    );
  }

  /// Status kehadiran seorang siswa pada hari ini (untuk Dashboard Guru).
  AttendanceStatus? todayStatusForStudent(String studentId) {
    final now = DateTime.now();
    for (final r in _records) {
      if (r.studentId == studentId && DateFormatter.isSameDay(r.date, now)) {
        return r.status;
      }
    }
    return null;
  }

  void markAllNotificationsRead() {
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }

  void _addNotification({
    required String title,
    required String body,
    required NotificationCategory category,
  }) {
    _notifications.insert(
      0,
      AppNotification(
        id: 'ntf-${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        body: body,
        category: category,
        createdAt: DateTime.now(),
      ),
    );
  }
}

/// InheritedNotifier agar seluruh widget dapat mengakses AppState dengan bersih.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState appState,
    required super.child,
  }) : super(notifier: appState);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope tidak ditemukan di widget tree.');
    return scope!.notifier!;
  }
}
