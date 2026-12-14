class AppUser {
  final int? id;
  final String name;
  final String email;
  final String passwordHash;
  final String role;
  final bool isVerified;
  final String verificationCode;
  final String authProvider;
  final DateTime createdAt;

  const AppUser({
    this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    this.role = 'Mahasiswa',
    this.isVerified = false,
    this.verificationCode = '',
    this.authProvider = 'local',
    required this.createdAt,
  });

  AppUser copyWith({
    int? id,
    String? name,
    String? email,
    String? passwordHash,
    String? role,
    bool? isVerified,
    String? verificationCode,
    String? authProvider,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      role: role ?? this.role,
      isVerified: isVerified ?? this.isVerified,
      verificationCode: verificationCode ?? this.verificationCode,
      authProvider: authProvider ?? this.authProvider,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'email': email,
      'password_hash': passwordHash,
      'role': role,
      'is_verified': isVerified ? 1 : 0,
      'verification_code': verificationCode,
      'auth_provider': authProvider,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      passwordHash: map['password_hash'] as String,
      role: map['role'] as String? ?? 'Mahasiswa',
      isVerified: (map['is_verified'] as int? ?? 0) == 1,
      verificationCode: map['verification_code'] as String? ?? '',
      authProvider: map['auth_provider'] as String? ?? 'local',
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}