class Pengumuman {
  final int? id;
  final int courseId;
  final String title;
  final String content;
  final bool isPinned;
  final DateTime createdAt;

  const Pengumuman({
    this.id,
    required this.courseId,
    required this.title,
    required this.content,
    this.isPinned = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'course_id': courseId,
      'title': title,
      'content': content,
      'is_pinned': isPinned ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Pengumuman.fromMap(Map<String, dynamic> map) {
    return Pengumuman(
      id: map['id'] as int?,
      courseId: map['course_id'] as int,
      title: map['title'] as String,
      content: map['content'] as String,
      isPinned: (map['is_pinned'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

class MateriKuliah {
  final int? id;
  final int courseId;
  final String title;
  final String url;
  final int meetingNumber;
  final DateTime createdAt;

  const MateriKuliah({
    this.id,
    required this.courseId,
    required this.title,
    required this.url,
    this.meetingNumber = 1,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'course_id': courseId,
      'title': title,
      'url': url,
      'meeting_number': meetingNumber,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory MateriKuliah.fromMap(Map<String, dynamic> map) {
    return MateriKuliah(
      id: map['id'] as int?,
      courseId: map['course_id'] as int,
      title: map['title'] as String,
      url: map['url'] as String,
      meetingNumber: map['meeting_number'] as int? ?? 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
