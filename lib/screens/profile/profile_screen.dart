import 'package:flutter/material.dart';
import 'dart:io';
import '../../data/dummy_data.dart';
import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../../widgets/glass_container.dart';
import '../../widgets/staggered_slide_animation.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';
import 'notifications_screen.dart';
import 'privacy_security_screen.dart';
import 'help_support_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  String _userName = 'Loading...';
  String _userEmail = '';
  double _userWeight = 0.0;
  int _userHeight = 0;
  int _userAge = 28;
  String _userGoal = '';
  String? _profileImagePath;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() async {
    final profile = await _authService.getUserProfile();
    final email = await _authService.getCurrentUserEmail();

    if (mounted) {
      setState(() {
        _userName = profile?['name'] ?? 'Agent';
        _userEmail = email ?? 'user@example.com';
        _userWeight = (profile?['weight'] ?? DummyData.currentUser.weight).toDouble();
        _userHeight = (profile?['height'] ?? DummyData.currentUser.height).toInt();
        _userAge = (profile?['age'] ?? 28).toInt();
        _userGoal = profile?['goal'] ?? DummyData.currentUser.goal;
        _profileImagePath = profile?['profileImagePath'];
      });
    }
  }

  void _logout() async {
    await _authService.logOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Header
            StaggeredSlideAnimation(
              index: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text('Profile',
                      style: Theme.of(context).textTheme.displayMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: const Icon(Icons.settings, size: 20),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // 3D Profile Card
            StaggeredSlideAnimation(
              index: 1,
              child: GlassContainer(
                padding: const EdgeInsets.all(24),
                shadows: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
                child: Column(
                  children: [
                    // Avatar with glow ring
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 2.5),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 45,
                        backgroundColor: AppColors.surfaceHighlight,
                        backgroundImage: _profileImagePath != null
                            ? FileImage(File(_profileImagePath!))
                            : NetworkImage(DummyData.currentUser.avatarUrl) as ImageProvider,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(_userName, style: Theme.of(context).textTheme.displayMedium),
                    const SizedBox(height: 4),
                    Text(_userEmail, style: const TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final result = await Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                          );
                          if (result == true) _loadUser();
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: const Text('Edit Profile'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Stats Row
            StaggeredSlideAnimation(
              index: 2,
              child: GlassContainer(
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildProfileStat('Weight', '${_userWeight.toStringAsFixed(1)} kg'),
                    Container(width: 1, height: 36, color: AppColors.glassBorder),
                    _buildProfileStat('Height', '$_userHeight cm'),
                    Container(width: 1, height: 36, color: AppColors.glassBorder),
                    _buildProfileStat('Age', '$_userAge yo'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Goal
            StaggeredSlideAnimation(
              index: 3,
              child: GlassContainer(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 10),
                        ],
                      ),
                      child: const Icon(Icons.flag, color: Colors.black, size: 22),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Current Goal', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                          const SizedBox(height: 4),
                          Text(_userGoal, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Settings List
            StaggeredSlideAnimation(
              index: 4,
              child: Column(
                children: [
                  _buildListTile(Icons.notifications_outlined, 'Notifications', () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()));
                  }),
                  const SizedBox(height: 10),
                  _buildListTile(Icons.security_outlined, 'Privacy & Security', () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacySecurityScreen()));
                  }),
                  const SizedBox(height: 10),
                  _buildListTile(Icons.help_outline, 'Help & Support', () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpSupportScreen()));
                  }),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Logout
            StaggeredSlideAnimation(
              index: 5,
              child: GestureDetector(
                onTap: _logout,
                child: GlassContainer(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  borderColor: AppColors.error.withValues(alpha: 0.3),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout, color: AppColors.error, size: 20),
                      SizedBox(width: 10),
                      Text('Logout', style: TextStyle(color: AppColors.error, fontWeight: FontWeight.bold, fontSize: 15)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
      ],
    );
  }

  Widget _buildListTile(IconData icon, String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceHighlight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
