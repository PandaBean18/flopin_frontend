import 'package:flutter/material.dart';
import 'feed_screen.dart';
import '../theme.dart';

class MainLayoutNavigation extends StatefulWidget {
  const MainLayoutNavigation({super.key});

  @override
  State<MainLayoutNavigation> createState() => _MainLayoutNavigationState();
}

class _MainLayoutNavigationState extends State<MainLayoutNavigation> {
  String _currentTab = "FEED"; // Tracks active structural viewpoint context

  void _showSystemDiagnosticsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: BrutalistTheme.cardBg,
        shape: const RoundedRectangleBorder(side: BorderSide(color: BrutalistTheme.borderColor, width: 2)),
        title: const Text('SYSTEM DIAGNOSTICS', style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.accentRed, fontWeight: FontWeight.bold, fontSize: 14)),
        content: const Text(
          'CORE SYSTEM RUNTIME: ONLINE (STABLE)\nAPI BRIDGE CONNECTIVITY: OK\nLOCAL NODE: NOIDA_SECTOR_62_JIIT\n\nFLOPIN LOG DISPATCH MATRIX v2.0.26',
          style: TextStyle(fontFamily: 'Monospace', fontSize: 12, height: 1.4, color: BrutalistTheme.textPrimary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ACKNOWLEDGE', style: TextStyle(fontFamily: 'Monospace', color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BrutalistTheme.darkBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar with manual vector canvas rendering
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
              child: Container(
                decoration: BoxDecoration(
                  color: BrutalistTheme.darkBg,
                  border: Border.all(color: BrutalistTheme.borderColor, width: 1.0),
                ),
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        // The Absolute Legend Table Flip Asset Logo
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          // decoration: BoxDecoration(
                          //   border: Border.all(color: BrutalistTheme.textPrimary, width: 1.5),
                          //   color: BrutalistTheme.cardBg, // Modern Dark Slate Surface[cite: 1]
                          // ),
                          child: const Text(
                            '┻━┻',
                            style: TextStyle(
                              fontFamily: 'Monospace',
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: BrutalistTheme.textPrimary, // Accent highlight color indicator[cite: 1]
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'FLOPIN',
                          style: TextStyle(
                            fontFamily: 'Serif', 
                            color: Colors.white, 
                            fontSize: 24, 
                            fontWeight: FontWeight.bold
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings, color: Colors.white70, size: 24),
                      onPressed: () => _showSystemDiagnosticsDialog(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
            ),
            
            // Core Display Viewport Context Section Switch
            Expanded(
              child: IndexedStack(
                index: _currentTab == "FEED" ? 0 : (_currentTab == "CONFESS" ? 1 : 2),
                children: [
                  const FailureFeedScreen(),
                  const Scaffold(backgroundColor: BrutalistTheme.darkBg, body: Center(child: Text('// INITIALIZE CONFESS TERMINAL INPUT', style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.accentGreen)))),
                  const Scaffold(backgroundColor: BrutalistTheme.darkBg, body: Center(child: Text('// PROFILE CONSOLE INSTANCE', style: TextStyle(fontFamily: 'Monospace', color: Colors.white)))),
                ],
              ),
            ),
          ],
        ),
      ),
      
      // Bottom navigation shell container
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: BrutalistTheme.borderColor, width: 2.0)),
        ),
        child: Row(
          children: [
            _buildBottomNavButton(label: 'FEED', icon: Icons.dehaze, isActive: _currentTab == "FEED"),
            _buildBottomNavButton(label: 'CONFESS', icon: Icons.explore_off, isActive: _currentTab == "CONFESS"),
            _buildBottomNavButton(label: 'PROFILE', icon: Icons.dashboard_customize, isActive: _currentTab == "PROFILE"),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavButton({required String label, required IconData icon, required bool isActive}) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentTab = label),
        child: Container(
          height: 60,
          color: isActive ? Colors.white : Colors.black,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: isActive ? Colors.black : BrutalistTheme.textSecondary, size: 20),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Monospace',
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isActive ? Colors.black : BrutalistTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Low-level custom vector graphics engine logic to draw the exact brand mark layout
class FloppyDiskLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintStroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final paintFill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Draw standard outer storage block shell box parameters
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paintStroke);
    
    // Draw internal metal hardware write-protect slider graphic component
    canvas.drawRect(const Rect.fromLTWH(6, 4, 12, 8), paintFill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}