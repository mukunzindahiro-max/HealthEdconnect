class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String? specialization;
  final String? phone;
  final String? dateOfBirth;
  final String? profileImageUrl;
  final DateTime? createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.specialization,
    this.phone,
    this.dateOfBirth,
    this.profileImageUrl,
    this.createdAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'patient',
      specialization: map['specialization'],
      phone: map['phone'],
      dateOfBirth: map['dateOfBirth'],
      profileImageUrl: map['profileImageUrl'],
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
      if (phone != null) 'phone': phone,
      if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
      if (profileImageUrl != null) 'profileImageUrl': profileImageUrl,
    };
  }

  bool get isProvider => role == 'provider';
  bool get isPatient => role == 'patient';
}
