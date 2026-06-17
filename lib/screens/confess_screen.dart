import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/failure_provider.dart';
import '../theme.dart';
import '../providers/user_provider.dart';
import'../providers/auth_provider.dart';

class ConfessScreen extends StatefulWidget {
  const ConfessScreen({super.key});

  @override
  State<ConfessScreen> createState() => _ConfessScreenState();
}

class _ConfessScreenState extends State<ConfessScreen> {
  final TextEditingController _storyController = TextEditingController();
  final FocusNode _storyFocusNode = FocusNode();
  bool _isStickerPanelOpen = false;
  int _selectedTagIndex = 0;
  int _currentLength = 0;

  // The comprehensive production category tracking parameters
  final List<Map<String, String>> _categories = [
    {"key": "General Mess", "label": "GENERAL MESS"},
    {"key": "Meeting Mishap", "label": "MEETING MISHAP"},
    {"key": "Client Chaos", "label": "CLIENT CHAOS"},
    {"key": "Production Meltdown", "label": "PRODUCTION MELTDOWN"},
    {"key": "Git Tangle", "label": "GIT TANGLE"},
    {"key": "Tutorial Hell", "label": "TUTORIAL HELL"},
    {"key": "Burnout", "label": "BURNOUT"},
    {"key": "Satrtup Burial", "label": "STARTUP BURIAL"},
    {"key": "Imposter Syndrome", "label": "IMPOSTER SYNDROME"},
  ];

  Color _getCategoryColor(String tagKey) {
    switch (tagKey) {
      case "PRODUCTION MELTDOWN": return const Color(0xFFFF3333);
      case "MEETING MISHAP": return const Color(0xFFFF007F);
      case "TUTORIAL HELL": return const Color(0xFF9D4EDD);
      case "IMPOSTER SYNDROME": return const Color(0xFF0052FF);
      case "GIT TANGLE": return const Color(0xFFFFB000);
      case "GENERAL MESS": return const Color(0xFFFF5722);
      case "BURNOUT & BRAIN-FADE": return const Color(0xFF7B7B7B);
      case "CLIENT CHAOS": return const Color(0xFFE0FA00);
      case "STARTUP BURIAL": return const Color(0xFF1A1A1A);
      default: return Colors.white;
    }
  }

  @override
  void initState() {
    super.initState();
    _storyController.addListener(() {
      setState(() {
        _currentLength = _storyController.text.length;
      });
    });
  }

  @override
  void dispose() {
    _storyController.dispose();
    super.dispose();
  }

  void _dispatchSubmission(FailureProvider provider) async {
    if (_storyController.text.trim().isEmpty) return;

    // Active system user reference token parameters
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final String targetCategory = _categories[_selectedTagIndex]["key"]!;

    final bool success = await provider.createFailure(
      userId: auth.currentUserId!,
      category: targetCategory,
      story: _storyController.text.trim(),
    );

    if (success && mounted) {
      _storyController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: BrutalistTheme.accentGreen,
          content: Text('CONFESSION LOGGED SECURELY', 
            style: TextStyle(fontFamily: 'Monospace', color: Colors.black, fontWeight: FontWeight.bold)),
        ),
      );
    }
  }

  void _insertStickerToken(String stickerName) {
    final String token = ':$stickerName:';
    final String currentText = _storyController.text;
    final int cursorPosition = _storyController.selection.baseOffset;

    if (cursorPosition < 0) {
      _storyController.text = currentText + token;
      _storyController.selection = TextSelection.fromPosition(
        TextPosition(offset: _storyController.text.length),
      );
    } else {
      final String prefix = currentText.substring(0, cursorPosition);
      final String suffix = currentText.substring(cursorPosition);

      _storyController.text = prefix + token + suffix;

      _storyController.selection = TextSelection.fromPosition(
        TextPosition(offset: cursorPosition + token.length),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FailureProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    return Scaffold(
      backgroundColor: BrutalistTheme.darkBg,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Brutalist Warning System Header Banner Module[cite: 1]
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: BrutalistTheme.cardBg, // Modern Dark Slate Surface[cite: 1]
                border: Border.all(color: BrutalistTheme.borderColor, width: 1.0), // Subtle Gray Outline[cite: 1]
              ),
              padding: const EdgeInsets.all(16.0),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CONFESS: LOG YOUR FLOP',
                    style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.accentRed, fontWeight: FontWeight.bold, fontSize: 13), // Incident Red[cite: 1]
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Be completely honest. Your technical flaws, workspace collapses, and retail mishaps are safe here.',
                    style: TextStyle(fontFamily: 'SansSerif', color: BrutalistTheme.textSecondary, fontSize: 13, height: 1.4), // Muted Silver-Gray[cite: 1]
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Operator Identity Handle Module (Uneditable / Fixed Frame State Setup)
            const Text(
              'OPERATOR HANDLE',
              style: TextStyle(fontFamily: 'Monospace', color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 11),
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 16.0),
              decoration: BoxDecoration(
                color: const Color(0xFF111114), // Muted surface tone showing inactive status
                border: Border.all(color: BrutalistTheme.borderColor, width: 1.0),
              ),
              child:  Text(
                '@${auth.currentUser!['username']}',
                style: const TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.textSecondary, fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),

            // Horizontal Dynamic Category Slider Component Matrix
            const Text(
              'SELECT CATEGORY',
              style: TextStyle(fontFamily: 'Monospace', color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 11),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 42,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final item = _categories[index];
                  final bool isActive = _selectedTagIndex == index;
                  final Color currentTagColor = _getCategoryColor(item["label"]!);

                  return GestureDetector(
                    onTap: () => setState(() => _selectedTagIndex = index),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8.0),
                      padding: const EdgeInsets.symmetric(horizontal: 14.0),
                      decoration: BoxDecoration(
                        // Shifts matching colors on click streams
                        color: isActive ? currentTagColor : Colors.transparent,
                        border: Border.all(
                          color: isActive ? currentTagColor : BrutalistTheme.borderColor, 
                          width: 1.0,
                        ),
                        borderRadius: BorderRadius.circular(2.0),
                      ),
                      child: Center(
                        child: Text(
                          item["label"]!,
                          style: TextStyle(
                            fontFamily: 'Monospace',
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isActive 
                                ? (currentTagColor == const Color(0xFF1A1A1A) ? Colors.white : Colors.black)
                                : BrutalistTheme.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'DISASTER STORY',
                  style: TextStyle(fontFamily: 'Monospace', color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 11),
                ),
                Text(
                  '$_currentLength / 500',
                  style: TextStyle(
                    fontFamily: 'Monospace',
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    // Active alert shift when approaching buffer sizes
                    color: _currentLength >= 450 ? BrutalistTheme.accentRed : BrutalistTheme.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Stack(
              children: [
                TextField(
                  controller: _storyController,
                  focusNode: _storyFocusNode,
                  maxLines: 6,
                  maxLength: 500,
                  style: const TextStyle(fontFamily: 'SansSerif', color: BrutalistTheme.textPrimary, fontSize: 14, height: 1.45),
                  buildCounter: (context, {required currentLength, required isFocused, maxLength}) => const SizedBox.shrink(),
                  decoration: InputDecoration(
                    hintText: 'Describe exactly what went wrong in pristine detail here...',
                    hintStyle: const TextStyle(fontFamily: 'SansSerif', color: BrutalistTheme.textSecondary, fontSize: 14),
                    filled: true,
                    fillColor: BrutalistTheme.cardBg,
                    // Defensive inner padding: giving 54.0px buffer on the RIGHT and TOP 
                    // so your typing paragraphs don't overlay underneath your floating button.
                    contentPadding: const EdgeInsets.only(left: 14.0, top: 44.0, bottom: 14.0, right: 54.0),
                    enabledBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: BrutalistTheme.borderColor, width: 1.0),
                      borderRadius: BorderRadius.zero,
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: BrutalistTheme.textPrimary, width: 1.5),
                      borderRadius: BorderRadius.zero,
                    ),
                  ),
                ),
                
                // Positioned Utility Lock Box matching the TOP-RIGHT canvas coordinates
                Positioned(
                  right: 8.0,
                  top: 8.0, // MOVED: Changed from bottom to top anchor
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _isStickerPanelOpen = !_isStickerPanelOpen;
                        if (_isStickerPanelOpen) {
                          FocusScope.of(context).unfocus(); // Dismiss soft keyboard cleanly
                        } else {
                          _storyFocusNode.requestFocus(); // Restore text input lane focus
                        }
                      });
                    },
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: _isStickerPanelOpen ? Colors.white : const Color(0xFF1B1B1F),
                        border: Border.all(
                          color: _isStickerPanelOpen ? Colors.white : BrutalistTheme.borderColor, 
                          width: 1.0
                        ),
                        borderRadius: BorderRadius.circular(2.0),
                      ),
                      child: Center(
                        child: Icon(
                          _isStickerPanelOpen ? Icons.keyboard_hide : Icons.sticky_note_2_outlined,
                          color: _isStickerPanelOpen ? Colors.black : Colors.white70,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Conditionally mount the live local unlocked asset array picker block
            if (_isStickerPanelOpen) ...[
              const SizedBox(height: 12),
              Consumer<UserProvider>(
                builder: (context, userProvider, child) {
                  final stickers = userProvider.profileUser?.availableStickers ?? [];
                  
                  return Container(
                    width: double.infinity,
                    height: 160, // Sized perfectly to mock standard device soft keyboard dimensions
                    decoration: BoxDecoration(
                      color: const Color(0xFF0C0C0E),
                      border: Border.all(color: BrutalistTheme.borderColor, width: 1.0),
                    ),
                    padding: const EdgeInsets.all(12.0),
                    child: stickers.isEmpty
                        ? const Center(
                            child: Text('// NO ASSETS EXTRACTED FROM NODE PROFILE', 
                              style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.textSecondary, fontSize: 11)))
                        : GridView.builder(
                            physics: const BouncingScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              childAspectRatio: 1.0,
                            ),
                            itemCount: stickers.length,
                            itemBuilder: (context, index) {
                              final sticker = stickers[index];
                              return GestureDetector(
                                onTapDown: (_) {
                                  // Lock text field focus persistently 
                                  _storyFocusNode.requestFocus();
                                  _insertStickerToken(sticker.name);
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: BrutalistTheme.cardBg,
                                    border: Border.all(color: BrutalistTheme.borderColor, width: 1.0),
                                  ),
                                  padding: const EdgeInsets.all(6.0),
                                  child: Image.network(
                                    sticker.url,
                                    fit: BoxFit.contain,
                                    errorBuilder: (c, e, s) => Center(
                                      child: Text(':${sticker.name}:', 
                                        style: const TextStyle(fontFamily: 'Monospace', fontSize: 9, color: Colors.amber)),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  );
                },
              ),
            ],
            const SizedBox(height: 24),

            // Execution Submit Dispatch Core Layer Button Command
            GestureDetector(
              onTap: _currentLength > 0 ? () => _dispatchSubmission(provider) : null,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14.0),
                decoration: BoxDecoration(
                  color: _currentLength > 0 ? BrutalistTheme.textPrimary : Colors.white.withOpacity(0.12),
                  border: Border.all(color: Colors.black, width: 1.0),
                  borderRadius: BorderRadius.circular(4.0),
                ),
                child: Center(
                  child: Text(
                    'POST MY FLOPEE STORY',
                    style: TextStyle(
                      fontFamily: 'Monospace',
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: _currentLength > 0 ? Colors.black : Colors.white.withOpacity(0.38),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

