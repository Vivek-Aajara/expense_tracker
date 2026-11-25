class UserModel {
  final String username;
  final String email;

  const UserModel({
    required this.username,
    required this.email,
  });

  Map<String, dynamic> toJson() => {
        'username': username,
        'email': email,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      username: (json['username'] as String?) ?? 'User',
      email: (json['email'] as String?) ?? '',
    );
  }
}

class TokenPair {
  final String access;
  final String refresh;

  const TokenPair({
    required this.access,
    required this.refresh,
  });

  factory TokenPair.fromJson(Map<String, dynamic> json) {
    return TokenPair(
      access: (json['access'] as String?) ?? '',
      refresh: (json['refresh'] as String?) ?? '',
    );
  }
}
