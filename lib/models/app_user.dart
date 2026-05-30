class AppUser {
  final String id;
  final String username;
  final String? email;
  final UserStats? stats; 

  AppUser({
    required this.id,
    required this.username,
    this.email,
    this.stats,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] ?? '',
      username: json['username'] ?? 'anonymous',
      email: json['email'],
      stats: json['stats'] != null ? UserStats.fromJson(json['stats']) : null,
    );
  }
}

class UserStats {
  final int postsCount;
  final int reactionsReceivedCount;

  UserStats({
    this.postsCount = 0,
    this.reactionsReceivedCount = 0,
  });

  factory UserStats.fromJson(Map<String, dynamic> json) {
    return UserStats(
      postsCount: json['posts_count'] ?? 0,
      reactionsReceivedCount: json['reactions_received_count'] ?? 0,
    );
  }
}