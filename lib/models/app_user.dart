class AppUser {
  final String id;
  final String username;
  final String? email;

  AppUser({
    required this.id,
    required this.username,
    this.email,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] ?? '',
      username: json['username'] ?? 'anonymous',
      email: json['email'],
    );
  }
}