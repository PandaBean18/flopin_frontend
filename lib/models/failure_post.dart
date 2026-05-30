import 'app_user.dart';
import 'reaction_counts.dart';
import 'sticker.dart';

class FailurePost {
  final String id;
  final String category;
  final String story;
  final String? createdAt;
  final AppUser? user; 
  final String? userId; 
  final ReactionCounts reactionCounts;
  final List<Sticker> stickers;

  FailurePost({
    required this.id,
    required this.category,
    required this.story,
    this.createdAt,
    this.user,
    this.userId,
    required this.reactionCounts,
    this.stickers = const [],
  });

  factory FailurePost.fromJson(Map<String, dynamic> json) {
    var stickerList = json['stickers'] as List?;
    List<Sticker> parsedStickers = stickerList != null
        ? stickerList.map((s) => Sticker.fromJson(s)).toList()
        : [];

    return FailurePost(
      id: json['id'] ?? '',
      category: json['category'] == null ? 'GENERAL MESS' : json['category'].toUpperCase(),
      story: json['story'] ?? '',
      createdAt: json['created_at'],
      user: json['user'] != null ? AppUser.fromJson(json['user']) : null,
      userId: json['user_id'],
      reactionCounts: ReactionCounts.fromJson(json['reaction_counts']),
      stickers: parsedStickers,
    );
  }
}