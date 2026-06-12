class UserEntity {
  final String email;
  final String passwordHash;
  final String name;

  UserEntity({
    required this.email,
    required this.passwordHash,
    required this.name,
  });

  Map<String, dynamic> toJson() {
    return {'email': email, 'passwordHash': passwordHash, 'name': name};
  }

  factory UserEntity.fromJson(Map<String, dynamic> json) {
    return UserEntity(
      email: json['email'] as String,
      passwordHash: json['passwordHash'] as String,
      name: json['name'] as String,
    );
  }
}
