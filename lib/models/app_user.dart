import 'sticker.dart';

class AppUser {
  final String id;
  final String username;
  final String? email;
  final String? profilePictureUrl;
  final UserStats? stats; 
  final List<Sticker> availableStickers; 

  AppUser({
    required this.id,
    required this.username,
    this.email,
    this.profilePictureUrl,
    this.stats,
    this.availableStickers = const [], 
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    var stickerList = json['available_stickers'] as List?;
    List<Sticker> parsedStickers = stickerList != null
        ? stickerList.map((s) => Sticker.fromJson(s)).toList()
        : [];

    return AppUser(
      id: json['id'] ?? '',
      username: json['username'] ?? 'anonymous',
      email: json['email'],
      profilePictureUrl: json['profile_picture_url'],
      stats: json['stats'] != null ? UserStats.fromJson(json['stats']) : null,
      availableStickers: parsedStickers,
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