class Mahasiswa {
  final int? id;
  final int courseId;
  final String nim;
  final String nama;
  final String kelas;
  final DateTime createdAt;

  const Mahasiswa({
    this.id,
    required this.courseId,
    required this.nim,
    required this.nama,
    this.kelas = '',
    required this.createdAt,
  });

  Mahasiswa copyWith({
    int? id,
    int? courseId,
    String? nim,
    String? nama,
    String? kelas,
    DateTime? createdAt,
  }) {
    return Mahasiswa(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      nim: nim ?? this.nim,
      nama: nama ?? this.nama,
      kelas: kelas ?? this.kelas,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'course_id': courseId,
      'nim': nim,
      'nama': nama,
      'kelas': kelas,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Mahasiswa.fromMap(Map<String, dynamic> map) {
    return Mahasiswa(
      id: map['id'] as int?,
      courseId: map['course_id'] as int,
      nim: map['nim'] as String,
      nama: map['nama'] as String,
      kelas: map['kelas'] as String? ?? '',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
