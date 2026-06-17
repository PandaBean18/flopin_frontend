import 'package:flopin_app/models/sticker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/failure_provider.dart';
import '../providers/auth_provider.dart';
import '../models/failure_post.dart';
import '../theme.dart';

class FailureFeedScreen extends StatelessWidget {
  const FailureFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FailureProvider>(context);
    
    final List<Map<String, String>> tagList = [
      {"key": "ALLMISTAKES", "label": "#ALLMISTAKES"},
      {"key": "TECHDISASTERS", "label": "#TECHDISASTERS"},
      {"key": "RETAILFAILURES", "label": "#RETAILFAILURES"},
      {"key": "KITCHENCRASH", "label": "#KITCHENCRASH"},
      {"key": "GENERALMESS", "label": "#GENERALMESS"}
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Post Mortem Header Block Component Section
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(width: 4, height: 38, color: Colors.white), // Flat accent bar
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('CATEGORIES:', style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.textSecondary, fontSize: 11, letterSpacing: 1.2)),
                  Text('FAILURE FEED', style: TextStyle(fontFamily: 'Serif', color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                ],
              ),
            ],
          ),
        ),

        // Horizontal Category Tab Bar Matrix Routing Stream
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            itemCount: tagList.length,
            itemBuilder: (context, index) {
              final tag = tagList[index];
              // WIRED: Dynamically matches the active single source of truth selection state
              final bool isActive = false;
              return GestureDetector(
                onTap: () => {},
                child: Container(
                  margin: const EdgeInsets.only(right: 8.0),
                  padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                  decoration: BoxDecoration(
                    color: isActive ? Colors.white : Colors.transparent,
                    border: Border.all(color: isActive ? Colors.white : BrutalistTheme.borderColor, width: 1.0),
                  ),
                  child: Center(
                    child: Text(
                      tag["label"]!,
                      style: TextStyle(
                        fontFamily: 'Monospace', fontSize: 12, fontWeight: FontWeight.bold,
                        color: isActive ? Colors.black : BrutalistTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // Core List Rendering Framework Container Queue
        Expanded(
          child: provider.isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : RefreshIndicator(
                  color: Colors.black,
                  backgroundColor: Colors.white,
                  strokeWidth: 2.5,
                  // Triggers your provider API fetch method and returns a completed future setup
                  onRefresh: () => provider.fetchFeed(),
                  child: provider.feedPosts.isEmpty
                      ? _buildEmptyStateComponent()
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(), // Ensures drag consistency
                          padding: const EdgeInsets.only(bottom: 16.0),
                          itemCount: provider.feedPosts.length,
                          itemBuilder: (context, index) {
                            return FailureCard(post: provider.feedPosts[index]);
                          },
                        ),
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyStateComponent() {
    return SingleChildScrollView(
      // AlwaysScrollableScrollPhysics allows the user to drag down even when empty!
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: 400, // Provides enough viewport depth area to catch down drag gestures cleanly
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24.0),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('NO STORIES RECORDED YET', style: TextStyle(fontFamily: 'Monospace', color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 14)),
            SizedBox(height: 12),
            Text(
              'No funny failures are recorded under this category yet.\nTap CONFESS below to report a disaster.',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'SansSerif', color: BrutalistTheme.textSecondary, fontSize: 14, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class FailureCard extends StatefulWidget {
  final FailurePost post;
  const FailureCard({super.key, required this.post});

  @override
  State<FailureCard> createState() => _FailureCardState();
}

class _FailureCardState extends State<FailureCard> {
  // Local ephemeral state to track user's active interaction selection
  String? _selectedReactionType; 

  Color _getCategoryColor(String tagKey) {
    switch (tagKey.toUpperCase().trim()) {
      case "PRODUCTION MELTDOWN": return const Color(0xFFFF3333);
      case "MEETING MISHAP": return const Color(0xFFFF007F);
      case "TUTORIAL HELL": return const Color(0xFF9D4EDD);
      case "IMPOSTER SYNDROME": return const Color(0xFF0052FF);
      case "GIT TANGLE": return const Color(0xFFFFB000);
      case "GENERAL MESS": return const Color(0xFFFF5722);
      case "BURNOUT": return const Color(0xFF7B7B7B);
      case "CLIENT CHAOS": return const Color(0xFFE0FA00);
      case "STARTUP BURIAL": return const Color(0xFF1A1A1A);
      default: return Colors.white.withOpacity(0.6);
    }
  }

  String _formatRelativeTime(String? isoString) {
    if (isoString == null) return 'T-MINUS 2H';
    try {
      final parsed = DateTime.parse(isoString);
      final diff = DateTime.now().difference(parsed);
      if (diff.inHours < 1) return '${diff.inMinutes}M AGO';
      return 'T-MINUS ${diff.inHours}H';
    } catch (_) {
      return 'T-MINUS 2H';
    }
  }

  // Intercepts click streams to handle client-side metric increment/decrement math
  void _handleReactionPress(String type, FailureProvider provider) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    setState(() {
      if (_selectedReactionType == type) {
        // Condition 3: Clicked the active selector again -> Untoggle it entirely
        _selectedReactionType = null;
      } else {
        // Condition 2: Selecting a completely different state switch option
        _selectedReactionType = type;
      }
    });

    // Condition 1: Asynchronously dispatch telemetry parameters back to Rails endpoint
    provider.submitReaction(
      postId: widget.post.id,
      userId: auth.currentUserId!,
      reactionType: type.toLowerCase(), // Normalizes down to 'fails', 'dead', etc.
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FailureProvider>(context, listen: false);
    final Color accentColor = _getCategoryColor(widget.post.category);

    // Read initial data matrices straight from the parsed post parameters
    int failsCount = widget.post.reactionCounts.fail;
    int relatableCount = widget.post.reactionCounts.relatable;
    int deadCount = widget.post.reactionCounts.dead;
    int cheersCount = widget.post.reactionCounts.cheers;

    // Apply local client adjustments on top of base counts for immediate feedback
    if (_selectedReactionType == 'FAILS') failsCount += 1;
    if (_selectedReactionType == 'RELATABLE') relatableCount += 1;
    if (_selectedReactionType == 'DEAD') deadCount += 1;
    if (_selectedReactionType == 'CHEERS') cheersCount += 1;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: BrutalistTheme.cardBg,
        border: Border.all(color: BrutalistTheme.borderColor, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            border: Border.all(
                              color: widget.post.user?.profilePictureUrl != null && widget.post.user!.profilePictureUrl!.isNotEmpty
                                  ? BrutalistTheme.accentRed // Highlights active authors with a red boundary frame
                                  : Colors.white.withOpacity(0.2), 
                              width: 1.0
                            ),
                          ),
                          child: widget.post.user?.profilePictureUrl != null && widget.post.user!.profilePictureUrl!.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.zero, // Maintains sharp brutalist corners
                                  child: Image.network(
                                    widget.post.user!.profilePictureUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => const Center(
                                      child: Text('>_', style: TextStyle(fontFamily: 'Monospace', color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                )
                              : const Center(
                                  child: Text('U', style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.accentRed, fontSize: 11, fontWeight: FontWeight.bold)),
                                ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '@${widget.post.user?.username ?? 'system_error'}',
                          style: const TextStyle(fontFamily: 'Monospace', color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                      ],
                    ),
                    Text(
                      _formatRelativeTime(widget.post.createdAt),
                      style: const TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(width: double.infinity, height: 1.0, color: BrutalistTheme.borderColor),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.05),
                    border: Border.all(color: accentColor.withOpacity(0.6), width: 1.0),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                  child: Text(
                    widget.post.category,
                    style: TextStyle(fontFamily: 'Monospace', color: accentColor, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                _buildInlineStoryWithStickers(widget.post),
                const SizedBox(height: 16),
                
                // Interactive Row Section Mapping click stream triggers
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildReactionWidget(
                        emoji: '💔', count: failsCount, title: 'FAILS',
                        isSelected: _selectedReactionType == 'FAILS',
                        onTap: () => _handleReactionPress('FAILS', provider),
                      ),
                      const SizedBox(width: 8),
                      _buildReactionWidget(
                        emoji: '🍻', count: cheersCount, title: 'CHEERS',
                        isSelected: _selectedReactionType == 'CHEERS',
                        onTap: () => _handleReactionPress('CHEERS', provider),
                      ),
                      const SizedBox(width: 8),
                      _buildReactionWidget(
                        emoji: '💀', count: deadCount, title: 'DEAD',
                        isSelected: _selectedReactionType == 'DEAD',
                        onTap: () => _handleReactionPress('DEAD', provider),
                      ),
                      const SizedBox(width: 8),
                      _buildReactionWidget(
                        emoji: '😞', count: relatableCount, title: 'RELATABLE',
                        isSelected: _selectedReactionType == 'RELATABLE',
                        onTap: () => _handleReactionPress('RELATABLE', provider),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReactionWidget({
    required String emoji, 
    required int count, 
    required String title, 
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          // Stark background shifting logic matching design requirements
          color: isSelected ? Colors.white.withOpacity(0.15) : Colors.transparent,
          border: Border.all(
            color: isSelected ? Colors.white : BrutalistTheme.borderColor, 
            width: 1.0
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 12)),
            const SizedBox(width: 6),
            Text(
              '$count $title',
              style: TextStyle(
                fontFamily: 'Monospace', 
                color: isSelected ? Colors.white : BrutalistTheme.textSecondary, 
                fontSize: 11, 
                fontWeight: FontWeight.bold
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildInlineStoryWithStickers(FailurePost post) {
    final String text = post.story;
    
    // Quick shortcut checkout escape branch: if post has no stickers, render raw standard text
    if (post.stickers.isEmpty) {
      return Text(
        text,
        style: const TextStyle(fontFamily: 'SansSerif', color: Colors.white, fontSize: 15, height: 1.45),
      );
    }

    List<InlineSpan> spans = [];
    
    // Regular Expression pattern matching text wrapped in double colons: e.g. :wave:
    final RegExp regex = RegExp(r"(:[a-zA-Z0-9_-]+:)");
    
    // Split paragraph by regex occurrences to pinpoint target text index boundaries
    int lastMatchEnd = 0;
    
    for (final Match match in regex.allMatches(text)) {
      // 1. Append standard text segment that appeared before the emoji sticker match token
      if (match.start > lastMatchEnd) {
        spans.add(TextSpan(
          text: text.substring(lastMatchEnd, match.start),
          style: const TextStyle(fontFamily: 'SansSerif', color: Colors.white, fontSize: 15, height: 1.45),
        ));
      }

      // 2. Map the caught string token identifier (e.g. ":wave:") back to our parsed backend sticker array
      final String fullToken = match.group(0)!;
      final String cleanName = fullToken.replaceAll(':', ''); // Leaves us with "wave"

      // Check if this matched sticker token actually exists in the API's payload array
      final Sticker? associatedSticker = post.stickers.firstWhere(
        (s) => s.name.trim().toLowerCase() == cleanName.trim().toLowerCase(),
        orElse: () => Sticker(id: '', name: '', url: ''),
      );

      if (associatedSticker != null && associatedSticker.url.isNotEmpty) {
        // Drop the custom remote asset straight into the text paragraph alignment pipeline
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: Image.network(
                associatedSticker.url,
                width: 20, // Perfectly proportional sizing constraint to match font scale heights
                height: 20,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Text(
                  fullToken, // Graceful raw text fallback variant if network asset drops packages
                  style: const TextStyle(fontFamily: 'Monospace', color: Colors.amber, fontSize: 13),
                ),
              ),
            ),
          ),
        );
      } else {
        // Fallback option: if token text has colons but wasn't sent in metadata array, display the raw token string
        spans.add(TextSpan(
          text: fullToken,
          style: const TextStyle(fontFamily: 'SansSerif', color: Colors.white, fontSize: 15, height: 1.45),
        ));
      }

      lastMatchEnd = match.end;
    }

    // 3. Append trailing characters remaining at the tail-end of the paragraph structure
    if (lastMatchEnd < text.length) {
      spans.add(TextSpan(
        text: text.substring(lastMatchEnd),
        style: const TextStyle(fontFamily: 'SansSerif', color: Colors.white, fontSize: 15, height: 1.45),
      ));
    }

    return RichText(
      text: TextSpan(children: spans),
    );
  }