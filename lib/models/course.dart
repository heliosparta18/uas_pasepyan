class Course {
  final int? id;
  final String code;
  final String name;
  final String lecturer;
  final String className;
  final int sks;
  final String semester;
  final String hari;
  final String jamMulai;
  final String jamSelesai;
  final String ruangan;
  final String deskripsiRps;
  final DateTime createdAt;

  const Course({
    this.id,
    required this.code,
    required this.name,
    required this.lecturer,
    this.className = '',
    this.sks = 2,
    this.semester = '',
    this.hari = '',
    this.jamMulai = '',
    this.jamSelesai = '',
    this.ruangan = '',
    this.deskripsiRps = '',
    required this.createdAt,
  });

  String get scheduleLabel {
    if (hari.isEmpty && jamMulai.isEmpty) return '';
    final time = jamMulai.isNotEmpty
        ? (jamSelesai.isNotEmpty ? '$jamMulai-$jamSelesai' : jamMulai)
        : '';
    return [hari, time, ruangan].where((e) => e.isNotEmpty).join(' • ');
  }

  Course copyWith({
    int? id,
    String? code,
    String? name,
    String? lecturer,
    String? className,
    int? sks,
    String? semester,
    String? hari,
    String? jamMulai,
    String? jamSelesai,
    String? ruangan,
    String? deskripsiRps,
    DateTime? createdAt,
  }) {
    return Course(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      lecturer: lecturer ?? this.lecturer,
      className: className ?? this.className,
      sks: sks ?? this.sks,
      semester: semester ?? this.semester,
      hari: hari ?? this.hari,
      jamMulai: jamMulai ?? this.jamMulai,
      jamSelesai: jamSelesai ?? this.jamSelesai,
      ruangan: ruangan ?? this.ruangan,
      deskripsiRps: deskripsiRps ?? this.deskripsiRps,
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
      'semester': semester,
      'hari': hari,
      'jam_mulai': jamMulai,
      'jam_selesai': jamSelesai,
      'ruangan': ruangan,
      'deskripsi_rps': deskripsiRps,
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
      semester: map['semester'] as String? ?? '',
      hari: map['hari'] as String? ?? '',
      jamMulai: map['jam_mulai'] as String? ?? '',
      jamSelesai: map['jam_selesai'] as String? ?? '',
      ruangan: map['ruangan'] as String? ?? '',
      deskripsiRps: map['deskripsi_rps'] as String? ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
