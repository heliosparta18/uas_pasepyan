enum MeetingMethod {
  luring('Luring'),
  daring('Daring');

  final String label;
  const MeetingMethod(this.label);

  static MeetingMethod fromString(String value) {
    return MeetingMethod.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MeetingMethod.luring,
    );
  }
}

enum AttendanceStatus {
  hadir('Hadir'),
  izin('Izin'),
  sakit('Sakit'),
  alpa('Alpa');

  final String label;
  const AttendanceStatus(this.label);

  static AttendanceStatus fromString(String value) {
    return AttendanceStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => AttendanceStatus.hadir,
    );
  }
}

class PertemuanBap {
  final int? id;
  final int courseId;
  final int meetingNumber;
  final DateTime date;
  final String topic;
  final MeetingMethod method;
  final String notes;

  const PertemuanBap({
    this.id,
    required this.courseId,
    required this.meetingNumber,
    required this.date,
    required this.topic,
    this.method = MeetingMethod.luring,
    this.notes = '',
  });

  PertemuanBap copyWith({
    int? id,
    int? courseId,
    int? meetingNumber,
    DateTime? date,
    String? topic,
    MeetingMethod? method,
    String? notes,
  }) {
    return PertemuanBap(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      meetingNumber: meetingNumber ?? this.meetingNumber,
      date: date ?? this.date,
      topic: topic ?? this.topic,
      method: method ?? this.method,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'course_id': courseId,
      'meeting_number': meetingNumber,
      'date': date.toIso8601String(),
      'topic': topic,
      'method': method.name,
      'notes': notes,
    };
  }

  factory PertemuanBap.fromMap(Map<String, dynamic> map) {
    return PertemuanBap(
      id: map['id'] as int?,
      courseId: map['course_id'] as int,
      meetingNumber: map['meeting_number'] as int,
      date: DateTime.parse(map['date'] as String),
      topic: map['topic'] as String,
      method: MeetingMethod.fromString(map['method'] as String? ?? 'luring'),
      notes: map['notes'] as String? ?? '',
    );
  }
}

class Presensi {
  final int? id;
  final int meetingId;
  final int studentId;
  final AttendanceStatus status;

  const Presensi({
    this.id,
    required this.meetingId,
    required this.studentId,
    this.status = AttendanceStatus.hadir,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'meeting_id': meetingId,
      'student_id': studentId,
      'status': status.name,
    };
  }

  factory Presensi.fromMap(Map<String, dynamic> map) {
    return Presensi(
      id: map['id'] as int?,
      meetingId: map['meeting_id'] as int,
      studentId: map['student_id'] as int,
      status: AttendanceStatus.fromString(map['status'] as String? ?? 'hadir'),
    );
  }
}
