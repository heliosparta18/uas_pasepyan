enum TaskStatus {
  pending,
  completed;

  String get label {
    switch (this) {
      case TaskStatus.pending:
        return 'Berjalan';
      case TaskStatus.completed:
        return 'Selesai Dinilai';
    }
  }

  static TaskStatus fromString(String value) {
    return TaskStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TaskStatus.pending,
    );
  }
}

enum TaskType {
  tugasMandiri('Tugas Mandiri'),
  tugasKelompok('Tugas Kelompok / PBL'),
  kuis('Kuis'),
  praktikum('Praktikum'),
  uts('UTS'),
  uas('UAS');

  final String label;
  const TaskType(this.label);

  static TaskType fromString(String value) {
    if (value == 'tugas') return TaskType.tugasMandiri;
    if (value == 'proyek') return TaskType.tugasKelompok;
    return TaskType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TaskType.tugasMandiri,
    );
  }
}

class TaskItem {
  final int? id;
  final int courseId;

  final String title;
  final String? description;
  final DateTime dueDate;
  final TaskStatus status;
  final TaskType taskType;
  final double weightPercent;
  final int gradedCount;
  final int totalStudents;
  final DateTime createdAt;

  // Opsional: menampung hasil query JOIN dari tabel courses untuk kebutuhan UI
  final String? courseCode;
  final String? courseName;
  final String? courseClassName;

  const TaskItem({
    this.id,
    required this.courseId,
    required this.title,
    this.description,
    required this.dueDate,
    this.status = TaskStatus.pending,
    this.taskType = TaskType.tugasMandiri,
    this.weightPercent = 10.0,
    this.gradedCount = 0,
    this.totalStudents = 30,
    required this.createdAt,
    this.courseCode,
    this.courseName,
    this.courseClassName,
  });

  /// Aturan bisnis: bernilai true hanya jika status bukan completed
  /// dan waktu sekarang sudah melewati dueDate.
  bool isOverdue([DateTime? referenceTime]) {
    if (status == TaskStatus.completed) return false;
    final now = referenceTime ?? DateTime.now();
    return now.isAfter(dueDate);
  }

  bool get needsGrading =>
      status != TaskStatus.completed || gradedCount < totalStudents;

  TaskItem copyWith({
    int? id,
    int? courseId,
    String? title,
    String? description,
    DateTime? dueDate,
    TaskStatus? status,
    TaskType? taskType,
    double? weightPercent,
    int? gradedCount,
    int? totalStudents,
    DateTime? createdAt,
    String? courseCode,
    String? courseName,
    String? courseClassName,
  }) {
    return TaskItem(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      taskType: taskType ?? this.taskType,
      weightPercent: weightPercent ?? this.weightPercent,
      gradedCount: gradedCount ?? this.gradedCount,
      totalStudents: totalStudents ?? this.totalStudents,
      createdAt: createdAt ?? this.createdAt,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      courseClassName: courseClassName ?? this.courseClassName,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'course_id': courseId,
      'title': title,
      'description': description,
      'due_date': dueDate.toIso8601String(),
      'status': status.name,
      'task_type': taskType.name,
      'weight_percent': weightPercent,
      'graded_count': gradedCount,
      'total_students': totalStudents,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory TaskItem.fromMap(Map<String, dynamic> map) {
    final rawWeight = map['weight_percent'];
    return TaskItem(
      id: map['id'] as int?,
      courseId: map['course_id'] as int,
      title: map['title'] as String,
      description: map['description'] as String?,
      dueDate: DateTime.parse(map['due_date'] as String),
      status: TaskStatus.fromString(map['status'] as String? ?? 'pending'),
      taskType:
          TaskType.fromString(map['task_type'] as String? ?? 'tugasMandiri'),
      weightPercent: rawWeight is num ? rawWeight.toDouble() : 10.0,
      gradedCount: map['graded_count'] as int? ?? 0,
      totalStudents: map['total_students'] as int? ?? 30,
      createdAt: DateTime.parse(map['created_at'] as String),
      courseCode: map['course_code'] as String?,
      courseName: map['course_name'] as String?,
      courseClassName: map['course_class_name'] as String?,
    );
  }
}
