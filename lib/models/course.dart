class Course {
  final int? id;
  final String code;
  final String name;
  final String lecturer;
  final DateTime createdAt;

  const Course({
    this.id,
    required this.code,
    required this.name,
    required this.lecturer,
    required this.createdAt,
  });

  Course copyWith({
    int? id,
    String? code,
    String? name,
    String? lecturer,
    DateTime? createdAt,
  }) {
    return Course(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      lecturer: lecturer ?? this.lecturer,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'code': code,
      'name': name,
      'lecturer': lecturer,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'] as int?,
      code: map['code'] as String,
      name: map['name'] as String,
      lecturer: (map['lecturer'] as String?) ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
