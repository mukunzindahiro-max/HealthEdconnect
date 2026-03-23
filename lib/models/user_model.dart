class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String? specialization;
  final DateTime? createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.specialization,
    this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'patient',
      specialization: map['specialization'],
      createdAt: map['createdAt']?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'role': role,
      if (specialization != null) 'specialization': specialization,
    };
  }

  bool get isProvider => role == 'provider';
  bool get isPatient => role == 'patient';
}
