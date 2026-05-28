class ReactionCounts {
  final int relatable;
  final int fail;
  final int dead;
  final int cheers;

  ReactionCounts({
    this.relatable = 0,
    this.fail = 0,
    this.dead = 0,
    this.cheers = 0,
  });

  factory ReactionCounts.fromJson(Map<String, dynamic>? json) {
    if (json == null) return ReactionCounts();
    return ReactionCounts(
      relatable: json['relatable'] ?? 0,
      fail: json['fail'] ?? 0,
      dead: json['dead'] ?? 0,
      cheers: json['cheers'] ?? 0
    );
  }
}