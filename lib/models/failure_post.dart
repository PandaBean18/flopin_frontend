import 'app_user.dart';
import 'reaction_counts.dart';

class FailurePost {
  final String id;
  final String category;
  final String story;
  final String? createdAt;
  final AppUser? user; // Populated in GET /posts feed list
  final String? userId; // Populated in POST creation response
  final ReactionCounts reactionCounts;

  FailurePost({
    required this.id,
    required this.category,
    required this.story,
    this.createdAt,
    this.user,
    this.userId,
    required this.reactionCounts,
  });

  factory FailurePost.fromJson(Map<String, dynamic> json) {
    return FailurePost(
      id: json['id'] ?? '',
      category: json['category'] == null ? 'GENERAL MESS' : json['category'].toUpperCase(),
      story: json['story'] ?? '',
      createdAt: json['created_at'],
      user: json['user'] != null ? AppUser.fromJson(json['user']) : null,
      userId: json['user_id'],
      reactionCounts: ReactionCounts.fromJson(json['reaction_counts']),
    );
  }
}