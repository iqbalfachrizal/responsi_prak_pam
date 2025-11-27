class UserModel {
  final String username;
  final String passwordHash;
  final String? photoPath;

  UserModel({
    required this.username,
    required this.passwordHash,
    this.photoPath,
  });

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'passwordHash': passwordHash,
      'photoPath': photoPath,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> m) => UserModel(
        username: m['username'] as String,
        passwordHash: m['passwordHash'] as String,
        photoPath: m['photoPath'] as String?,
      );
}
