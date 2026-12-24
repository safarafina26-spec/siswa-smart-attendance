/// Model sesi QR Code dinamis yang dibuat oleh Guru/Admin.
class QrSession {
  const QrSession({
    required this.code,
    required this.title,
    required this.createdBy,
    required this.expiresAt,
    this.isActive = true,
  });

  final String code;
  final String title;
  final String createdBy;
  final DateTime expiresAt;
  final bool isActive;

  bool get isValid => isActive && DateTime.now().isBefore(expiresAt);
}
