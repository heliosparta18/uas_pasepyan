enum SubmissionStatus {
  sudahKumpul('Sudah Kumpul'),
  terlambat('Terlambat'),
  belumKumpul('Belum Kumpul');

  final String label;
  const SubmissionStatus(this.label);

  static SubmissionStatus fromString(String value) {
    return SubmissionStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SubmissionStatus.belumKumpul,
    );
  }
}

class NilaiTugas {
  final int? id;
  final int studentId;
  final int taskId;
  final double? score;
  final String feedback;
  final SubmissionStatus status;

  const NilaiTugas({
    this.id,
    required this.studentId,
    required this.taskId,
    this.score,
    this.feedback = '',
    this.status = SubmissionStatus.belumKumpul,
  });

  NilaiTugas copyWith({
    int? id,
    int? studentId,
    int? taskId,
    double? score,
    String? feedback,
    SubmissionStatus? status,
  }) {
    return NilaiTugas(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      taskId: taskId ?? this.taskId,
      score: score ?? this.score,
      feedback: feedback ?? this.feedback,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'student_id': studentId,
      'task_id': taskId,
      'score': score,
      'feedback': feedback,
      'status': status.name,
    };
  }

  factory NilaiTugas.fromMap(Map<String, dynamic> map) {
    final rawScore = map['score'];
    return NilaiTugas(
      id: map['id'] as int?,
      studentId: map['student_id'] as int,
      taskId: map['task_id'] as int,
      score: rawScore is num ? rawScore.toDouble() : null,
      feedback: map['feedback'] as String? ?? '',
      status: SubmissionStatus.fromString(
        map['status'] as String? ?? 'belumKumpul',
      ),
    );
  }
}
