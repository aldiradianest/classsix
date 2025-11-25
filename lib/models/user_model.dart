// ============================================
// FILE: lib/models/user_model.dart
// REPLACE FILE YANG LAMA
// ============================================
class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? classLevel;
  final String? photoUrl;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.classLevel,
    this.photoUrl,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'student',
      classLevel: map['classLevel'],
      photoUrl: map['photoUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'role': role,
      'classLevel': classLevel,
      'photoUrl': photoUrl,
      'createdAt': DateTime.now(),
    };
  }

  // Method untuk copy dengan perubahan
  UserModel copyWith({
    String? name,
    String? classLevel,
    String? photoUrl,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      role: role,
      classLevel: classLevel ?? this.classLevel,
      photoUrl: photoUrl ?? this.photoUrl,
    );
  }
}
