/// Status sesi mata pelajaran.
enum ScheduleSessionStatus {
  completed,
  ongoing,
  upcoming,
}

/// Model jadwal mata pelajaran.
class ScheduleItem {
  const ScheduleItem({
    required this.id,
    required this.dayIndex,
    required this.subject,
    required this.teacherName,
    required this.room,
    required this.startTime,
    required this.endTime,
    required this.sessionStatus,
    this.isAttended = false,
  });

  final String id;
  final int dayIndex; // 1 = Senin .. 6 = Sabtu
  final String subject;
  final String teacherName;
  final String room;
  final String startTime;
  final String endTime;
  final ScheduleSessionStatus sessionStatus;
  final bool isAttended;

  ScheduleItem copyWith({
    ScheduleSessionStatus? sessionStatus,
    bool? isAttended,
  }) {
    return ScheduleItem(
      id: id,
      dayIndex: dayIndex,
      subject: subject,
      teacherName: teacherName,
      room: room,
      startTime: startTime,
      endTime: endTime,
      sessionStatus: sessionStatus ?? this.sessionStatus,
      isAttended: isAttended ?? this.isAttended,
    );
  }
}
