class Course {
  final int? id;
  final String code;
  final String name;
  final String lecturer;
  final String className;
  final int sks;
  final DateTime createdAt;

  const Course({
    this.id,
    required this.code,
    required this.name,
    required this.lecturer,
    this.className = '',
    this.sks = 2,
    required this.createdAt,
  });

  Course copyWith({
    int? id,
    String? code,
    String? name,
    String? lecturer,
    String? className,
    int? sks,
    DateTime? createdAt,
  }) {
    return Course(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      lecturer: lecturer ?? this.lecturer,
      className: className ?? this.className,
      sks: sks ?? this.sks,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'code': code,
      'name': name,
      'lecturer': lecturer,
      'class_name': className,
      'sks': sks,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'] as int?,
      code: map['code'] as String,
      name: map['name'] as String,
      lecturer: map['lecturer'] as String? ?? '',
      className: map['class_name'] as String? ?? '',
      sks: map['sks'] as int? ?? 2,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
