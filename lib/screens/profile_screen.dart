import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/auth_provider.dart';
import '../services/media_service.dart';
import 'package:image_picker/image_picker.dart';
import '../theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();
  
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.currentUserId != null) {
        Provider.of<UserProvider>(context, listen: false).fetchUserProfile(auth.currentUserId!);
      }
    });
  }

  String _formatQuantity(int val) {
    if (val >= 1000) return '${(val / 1000).toStringAsFixed(1)}K';
    return '$val';
  }

  // Orchestrates native image picking and invokes mediaService.uploadAvatar
  Future<void> _handleAvatarUpload(UserProvider userProvider) async {
    final mediaService = Provider.of<MediaService>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (pickedFile == null) return;
      final File imageFile = File(pickedFile.path);
      
      setState(() => _isUploading = true);

      final response = await mediaService.uploadAvatar(imageFile: imageFile, userId: auth.currentUserId!);

      if (response != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: BrutalistTheme.accentGreen,
            content: Text('AVATAR IMAGE SYNCHRONIZED // REFRESHING SYSTEM NODE', 
              style: TextStyle(fontFamily: 'Monospace', color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        );
        // Force profile model reload loop over network wire
        await userProvider.fetchUserProfile(auth.currentUserId!);
      } else {
        throw Exception("Avatar pipeline sync failed.");
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: BrutalistTheme.accentRed,
          content: Text('TRANSMISSION DISASTER // AVATAR REJECTED BY NODE', 
            style: TextStyle(fontFamily: 'Monospace', color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _handleStickerUpload(UserProvider userProvider) async {
    final mediaService = Provider.of<MediaService>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (pickedFile == null) return;
      final File imageFile = File(pickedFile.path);

      if (!mounted) return;

      String? stickerName = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          final TextEditingController nameController = TextEditingController();
          return AlertDialog(
            backgroundColor: BrutalistTheme.cardBg,
            shape: const RoundedRectangleBorder(side: BorderSide(color: BrutalistTheme.borderColor, width: 1.0)),
            title: const Text('ASSIGN STICKER ALIAS', style: TextStyle(fontFamily: 'Monospace', color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
            content: TextField(
              controller: nameController,
              autofocus: true,
              style: const TextStyle(fontFamily: 'Monospace', color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'e.g., mad_compiler',
                hintStyle: TextStyle(color: BrutalistTheme.textSecondary),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: BrutalistTheme.borderColor)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white)),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, null),
                child: const Text('ABORT', style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.textSecondary)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, nameController.text.trim()),
                child: const Text('CONFIRM', style: TextStyle(fontFamily: 'Monospace', color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      );

      if (stickerName == null || stickerName.isEmpty) return;

      setState(() => _isUploading = true);

      final response = await mediaService.uploadSticker(
        imageFile: imageFile,
        stickerName: stickerName,
        userId: auth.currentUserId!
      );

      if (response != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: BrutalistTheme.accentGreen,
            content: Text('ASSET INGESTION SUCCESSFUL // REFRESHING SYSTEM NODE', 
              style: TextStyle(fontFamily: 'Monospace', color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        );
        await userProvider.fetchUserProfile(auth.currentUserId!);
      } else {
        throw Exception("Ingestion pipeline failed.");
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: BrutalistTheme.accentRed,
          content: Text('TRANSMISSION DISASTER // ASSET PIPELINE REJECTED BY NODE', 
            style: TextStyle(fontFamily: 'Monospace', color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.profileUser;

    return Scaffold(
      backgroundColor: BrutalistTheme.darkBg,
      body: userProvider.isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : user == null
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
                          color: BrutalistTheme.cardBg,
                          border: Border.all(color: BrutalistTheme.borderColor, width: 1.0),
                        ),
                        child: Row(
                          children: [
                            // DYNAMIC INTERACTIVE AVATAR CORE FRAME
                            GestureDetector(
                              onTap: _isUploading ? null : () => _handleAvatarUpload(userProvider),
                              child: Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: BrutalistTheme.cardBg,
                                  border: Border.all(
                                    color: _isUploading ? BrutalistTheme.textSecondary : BrutalistTheme.accentRed, 
                                    width: 1.5
                                  ),
                                ),
                                child: _isUploading
                                    ? const Padding(
                                        padding: EdgeInsets.all(10.0),
                                        child: CircularProgressIndicator(color: BrutalistTheme.accentRed, strokeWidth: 1.5),
                                      )
                                    : user.profilePictureUrl != null && user.profilePictureUrl!.isNotEmpty
                                        ? Image.network(
                                            user.profilePictureUrl!,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) => _buildFallbackAvatarText(),
                                          )
                                        : _buildFallbackAvatarText(),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('CURRENT AGENT CONSOLE:', style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.textSecondary, fontSize: 10, letterSpacing: 0.5)),
                                const SizedBox(height: 2),
                                Text(
                                  '@${user.username}',
                                  style: const TextStyle(fontFamily: 'Monospace', color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'MESSY STATISTICS',
                        style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 1.0),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatsGridCard(
                              label: 'STORIES CHRONICLED',
                              value: '${user.stats?.postsCount ?? 0}',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatsGridCard(
                              label: 'TOTAL FAILS REC',
                              value: _formatQuantity(user.stats?.reactionsReceivedCount ?? 0),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: _isUploading ? null : () => _handleStickerUpload(userProvider),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14.0),
                          decoration: BoxDecoration(
                            color: _isUploading ? Colors.transparent : Colors.white,
                            border: Border.all(color: Colors.white, width: 1.0),
                          ),
                          child: Center(
                            child: _isUploading
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.0),
                                  )
                                : const Text(
                                    'UPLOAD A CUSTOM STICKER',
                                    style: TextStyle(fontFamily: 'Monospace', color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12),
                                  ),
                          ),
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          Provider.of<AuthProvider>(context, listen: false).logOut();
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
                              style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.accentRed, fontWeight: FontWeight.bold, fontSize: 13),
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

  Widget _buildFallbackAvatarText() {
    return Container(
      color: BrutalistTheme.accentRed.withOpacity(0.1),
      child: const Center(
        child: Text(
          'U', 
          style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.accentRed, fontWeight: FontWeight.bold, fontSize: 16)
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
          Text(label, style: const TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.textSecondary, fontSize: 9, letterSpacing: 0.5)),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontFamily: 'Monospace', color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSystemDisconnectState(UserProvider userProvider) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('SYSTEM OFFLINE // NO PROFILE PARSED', style: TextStyle(fontFamily: 'Monospace', color: BrutalistTheme.accentRed)),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, shape: const LinearBorder()),
            onPressed: () => userProvider.fetchUserProfile(auth.currentUserId!),
            child: const Text('RECONNECT NODE', style: TextStyle(fontFamily: 'Monospace', fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }
}