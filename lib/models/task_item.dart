enum TaskStatus {
  pending,
  completed;

  String get label {
    switch (this) {
      case TaskStatus.pending:
        return 'Aktif';
      case TaskStatus.completed:
        return 'Selesai';
    }
  }

  static TaskStatus fromString(String value) {
    return TaskStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TaskStatus.pending,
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
  final DateTime createdAt;

  // Opsional: menampung hasil query JOIN dari tabel courses untuk kebutuhan UI
  final String? courseCode;
  final String? courseName;

  const TaskItem({
    this.id,
    required this.courseId,

    required this.title,
    this.description,
    required this.dueDate,
    this.status = TaskStatus.pending,
    required this.createdAt,
    this.courseCode,
    this.courseName,
  });

  /// Aturan bisnis: bernilai true hanya jika status bukan completed
  /// dan waktu sekarang sudah melewati dueDate.
  bool isOverdue([DateTime? referenceTime]) {
    if (status == TaskStatus.completed) return false;
    final now = referenceTime ?? DateTime.now();
    return now.isAfter(dueDate);
  }

  TaskItem copyWith({
    int? id,
    int? courseId,

    String? title,
    String? description,
    DateTime? dueDate,
    TaskStatus? status,
    DateTime? createdAt,
    String? courseCode,
    String? courseName,
  }) {
    return TaskItem(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,

      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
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
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory TaskItem.fromMap(Map<String, dynamic> map) {
    return TaskItem(
      id: map['id'] as int?,
      courseId: map['course_id'] as int,
      
      title: map['title'] as String,
      description: map['description'] as String?,
      dueDate: DateTime.parse(map['due_date'] as String),
      status: TaskStatus.fromString(map['status'] as String? ?? 'pending'),
      createdAt: DateTime.parse(map['created_at'] as String),
      courseCode: map['course_code'] as String?,
      courseName: map['course_name'] as String?,
    );
  }
}
