/// Status kehadiran siswa.
enum AttendanceStatus {
  hadir,
  terlambat,
  izin,
  sakit,
  alpha,
}

/// Metode absensi yang digunakan.
enum AttendanceMethod {
  qr,
  gps,
  selfie,
  manual,
}

extension AttendanceStatusX on AttendanceStatus {
  String get label {
    switch (this) {
      case AttendanceStatus.hadir:
        return 'Hadir';
      case AttendanceStatus.terlambat:
        return 'Terlambat';
      case AttendanceStatus.izin:
        return 'Izin';
      case AttendanceStatus.sakit:
        return 'Sakit';
      case AttendanceStatus.alpha:
        return 'Alpha';
    }
  }
}

extension AttendanceMethodX on AttendanceMethod {
  String get label {
    switch (this) {
      case AttendanceMethod.qr:
        return 'QR Code';
      case AttendanceMethod.gps:
        return 'GPS Lokasi';
      case AttendanceMethod.selfie:
        return 'Selfie';
      case AttendanceMethod.manual:
        return 'Admin / Sistem';
    }
  }
}

/// Model satu catatan absensi harian siswa.
class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.date,
    required this.status,
    required this.method,
    this.checkInTime,
    this.checkOutTime,
    this.locationName,
    this.distanceMeters,
    this.note,
  });

  final String id;
  final String studentId;
  final String studentName;
  final DateTime date;
  final AttendanceStatus status;
  final AttendanceMethod method;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String? locationName;
  final double? distanceMeters;
  final String? note;

  AttendanceRecord copyWith({
    DateTime? checkOutTime,
    AttendanceStatus? status,
    String? note,
  }) {
    return AttendanceRecord(
      id: id,
      studentId: studentId,
      studentName: studentName,
      date: date,
      status: status ?? this.status,
      method: method,
      checkInTime: checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      locationName: locationName,
      distanceMeters: distanceMeters,
      note: note ?? this.note,
    );
  }
}
