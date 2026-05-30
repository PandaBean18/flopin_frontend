import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Schedule the network execution payload directly on the layout lifecycle initialization pass
    WidgetsBinding.instance.addPostFrameCallback((_) {
      const String operatorUserId = "3a1f5f9e-dcf8-4c88-8e39-9c06e3719574"; // Your explicit hardcoded session UUID
      Provider.of<UserProvider>(context, listen: false).fetchUserProfile(operatorUserId);
    });
  }

  // Format quantities above 1K precisely to match your typography layout preferences
  String _formatQuantity(int val) {
    if (val >= 1000) return '${(val / 1000).toStringAsFixed(1)}K';
    return '$val';
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      backgroundColor: BrutalistTheme.darkBg, // Pitch-Black Backdrop
      body: userProvider.isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : userProvider.profileUser == null
              ? _buildSystemDisconnectState(userProvider)
              : Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Active Operator Identity Profile Badge Banner
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color: BrutalistTheme.cardBg, // Modern Dark Slate Surface
                          border: Border.all(color: BrutalistTheme.borderColor, width: 1.0), // Subtle Gray Outline
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: BrutalistTheme.accentRed.withOpacity(0.1),
                                border: Border.all(color: BrutalistTheme.accentRed, width: 1.5),
                              ),
                              child: const Center(
                                child: Text('U', style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.accentRed, fontWeight: FontWeight.bold, fontSize: 16)),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('CURRENT AGENT CONSOLE:', style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.textSecondary, fontSize: 10, letterSpacing: 0.5)),
                                const SizedBox(height: 2),
                                Text(
                                  '@${userProvider.profileUser!.username}',
                                  style: const TextStyle(fontFamily: 'Monospace', color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Messy Statistics Header Identifier
                      const Text(
                        'MESSY STATISTICS',
                        style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1.0),
                      ),
                      const SizedBox(height: 12),

                      // Horizontal Split Statistics Dashboard Row Grid (Flat 0.dp Grid Modules)
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatsGridCard(
                              label: 'STORIES CHRONICLED',
                              value: '${userProvider.profileUser!.stats?.postsCount ?? 0}',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatsGridCard(
                              label: 'TOTAL FAILS REC',
                              value: _formatQuantity(userProvider.profileUser!.stats?.reactionsReceivedCount ?? 0),
                            ),
                          ),
                        ],
                      ),
                      
                      const Spacer(), // Pushes the sign-out command cleanly to the layout baseline

                      // High-Contrast Brutalist Sign Out Teardown Command Button
                      GestureDetector(
                        onTap: () {
                          userProvider.clearSession();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: BrutalistTheme.accentRed,
                              content: Text('SESSION BROKEN // DISCONNECTED FROM CORE NODE', 
                                style: TextStyle(fontFamily: 'Monospace', color: Colors.white, fontWeight: FontWeight.bold)),
                            ),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14.0),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            border: Border.all(color: BrutalistTheme.accentRed.withOpacity(0.5), width: 1.5),
                            borderRadius: BorderRadius.circular(4.0),
                          ),
                          child: const Center(
                            child: Text(
                              'SIGN OUT / DISCONNECT SESSION',
                              style: TextStyle(
                                fontFamily: 'Monospace',
                                color: BrutalistTheme.accentRed,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
    );
  }

  Widget _buildStatsGridCard({required String label, required String value}) {
    return Container(
      decoration: BoxDecoration(
        color: BrutalistTheme.cardBg,
        border: Border.all(color: BrutalistTheme.borderColor, width: 1.0),
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.textSecondary, fontSize: 9, letterSpacing: 0.5),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(fontFamily: 'Monospace', color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildSystemDisconnectState(UserProvider userProvider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('SYSTEM OFFLINE // NO PROFILE PARSED', style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.accentRed)),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, shape: const LinearBorder()),
            onPressed: () => userProvider.fetchUserProfile("10a0da2d-a063-4087-89cd-9d5067f415f4"),
            child: const Text('RECONNECT NODE', style: TextStyle(fontFamily: 'Monospace', fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }
}