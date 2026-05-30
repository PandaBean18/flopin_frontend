import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/failure_provider.dart';
import '../theme.dart';

class ConfessScreen extends StatefulWidget {
  const ConfessScreen({super.key});

  @override
  State<ConfessScreen> createState() => _ConfessScreenState();
}

class _ConfessScreenState extends State<ConfessScreen> {
  final TextEditingController _storyController = TextEditingController();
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
    const String activeUserId = "3a1f5f9e-dcf8-4c88-8e39-9c06e3719574"; 
    final String targetCategory = _categories[_selectedTagIndex]["key"]!;

    final bool success = await provider.createFailure(
      userId: activeUserId,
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

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FailureProvider>(context, listen: false);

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
              child: const Text(
                '@rndbn',
                style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.textSecondary, fontSize: 14, fontWeight: FontWeight.bold),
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

            // Disaster Narrative Text Entry Terminal System Area Context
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
            TextField(
              controller: _storyController,
              maxLines: 6,
              maxLength: 500,
              style: const TextStyle(fontFamily: 'SansSerif', color: BrutalistTheme.textPrimary, fontSize: 14, height: 1.45),
              buildCounter: (context, {required currentLength, required isFocused, maxLength}) => const SizedBox.shrink(), // Destroys generic material counter layout
              decoration: const InputDecoration(
                hintText: 'Describe exactly what went wrong in pristine detail here...',
                hintStyle: TextStyle(fontFamily: 'SansSerif', color: BrutalistTheme.textSecondary, fontSize: 14),
                filled: true,
                fillColor: BrutalistTheme.cardBg,
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: BrutalistTheme.borderColor, width: 1.0),
                  borderRadius: BorderRadius.zero,
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: BrutalistTheme.textPrimary, width: 1.5),
                  borderRadius: BorderRadius.zero,
                ),
              ),
            ),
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