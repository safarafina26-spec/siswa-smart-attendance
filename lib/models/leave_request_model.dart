/// Jenis pengajuan ketidakhadiran.
enum LeaveType {
  sakit,
  izin,
  dispensasi,
}

/// Status persetujuan pengajuan.
enum LeaveStatus {
  pending,
  approved,
  rejected,
}

extension LeaveTypeX on LeaveType {
  String get label {
    switch (this) {
      case LeaveType.sakit:
        return 'Sakit';
      case LeaveType.izin:
        return 'Izin';
      case LeaveType.dispensasi:
        return 'Dispensasi';
    }
  }
}

extension LeaveStatusX on LeaveStatus {
  String get label {
    switch (this) {
      case LeaveStatus.pending:
        return 'Menunggu';
      case LeaveStatus.approved:
        return 'Disetujui';
      case LeaveStatus.rejected:
        return 'Ditolak';
    }
  }
}

/// Model pengajuan izin, sakit, atau dispensasi.
class LeaveRequest {
  const LeaveRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.className,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.attachmentName,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String className;
  final LeaveType type;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final String attachmentName;
  final LeaveStatus status;
  final DateTime createdAt;

  LeaveRequest copyWith({LeaveStatus? status}) {
    return LeaveRequest(
      id: id,
      studentId: studentId,
      studentName: studentName,
      className: className,
      type: type,
      startDate: startDate,
      endDate: endDate,
      reason: reason,
      attachmentName: attachmentName,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}
