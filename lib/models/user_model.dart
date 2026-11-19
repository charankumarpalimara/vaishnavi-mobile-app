class UserModel {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? password;
  final String? address;
  final String? notes;
  final String? photoUrl;
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.password,
    this.address,
    this.notes,
    this.photoUrl,
    this.createdAt,
  });

  UserModel copyWith({
    String? name,
    String? phone,
    String? email,
    String? password,
    String? address,
    String? notes,
    String? photoUrl,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      password: password ?? this.password,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'password': password,
      'address': address,
      'notes': notes,
      'photoUrl': photoUrl,
      'createdAt': createdAt != null
          ? createdAt!.toIso8601String()
          : DateTime.now().toIso8601String(),
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String? ?? 'usr_1',
      name: map['name'] as String? ?? 'Valued Customer',
      phone: map['phone'] as String? ?? '',
      email: map['email'] as String?,
      password: map['password'] as String?,
      address: map['address'] as String?,
      notes: map['notes'] as String?,
      photoUrl: map['photoUrl'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
