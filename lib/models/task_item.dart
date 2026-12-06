enum TaskStatus {
  todo('todo', 'Belum Mulai'),
  inProgress('in_progress', 'Dikerjakan'),
  done('done', 'Selesai');

  final String dbValue;
  final String label;

  const TaskStatus(this.dbValue, this.label);

  static TaskStatus fromDb(String value) {
    return TaskStatus.values.firstWhere(
      (s) => s.dbValue == value,
      orElse: () => TaskStatus.todo,
    );
  }
}

class TaskItem {
  final int? id;
  final int courseId;
  final String? courseName;
  final String? courseCode;
  final String title;
  final String description;
  final DateTime dueDate;
  final TaskStatus status;
  final DateTime createdAt;

  const TaskItem({
    this.id,
    required this.courseId,
    this.courseName,
    this.courseCode,
    required this.title,
    this.description = '',
    required this.dueDate,
    this.status = TaskStatus.todo,
    required this.createdAt,
  });

  /// Aturan bisnis: tugas dianggap terlambat jika belum selesai
  /// dan tenggat waktunya sudah melewati waktu acuan [now].
  bool isOverdue([DateTime? now]) {
    if (status == TaskStatus.done) return false;
    final reference = now ?? DateTime.now();
    return dueDate.isBefore(reference);
  }

  TaskItem copyWith({
    int? id,
    int? courseId,
    String? courseName,
    String? courseCode,
    String? title,
    String? description,
    DateTime? dueDate,
    TaskStatus? status,
    DateTime? createdAt,
  }) {
    return TaskItem(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      courseName: courseName ?? this.courseName,
      courseCode: courseCode ?? this.courseCode,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'course_id': courseId,
      'title': title,
      'description': description,
      'due_date': dueDate.toIso8601String(),
      'status': status.dbValue,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory TaskItem.fromMap(Map<String, dynamic> map) {
    return TaskItem(
      id: map['id'] as int?,
      courseId: map['course_id'] as int,
      courseName: map['course_name'] as String?,
      courseCode: map['course_code'] as String?,
      title: map['title'] as String,
      description: (map['description'] as String?) ?? '',
      dueDate: DateTime.parse(map['due_date'] as String),
      status: TaskStatus.fromDb(map['status'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
