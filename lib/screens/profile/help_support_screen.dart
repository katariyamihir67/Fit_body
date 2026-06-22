import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import 'ai_chat_screen.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({Key? key}) : super(key: key);

  Future<void> _launchUrl(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url)) {
      debugPrint('Could not launch $urlString');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceHighlight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Icon(Icons.headset_mic, size: 50, color: AppColors.primary),
                SizedBox(height: 16),
                Text('How can we help you?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text(
                  'Our support team is available 24/7 to assist you with any questions or issues regarding the Fit Body app.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'Contact Us',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          _buildSupportTile(
            icon: Icons.email_outlined,
            title: 'Email Support',
            subtitle: 'katariyamihir67@gmail.com',
            onTap: () => _launchUrl('mailto:katariyamihir67@gmail.com'),
          ),
          const Divider(color: AppColors.surfaceHighlight),
          _buildSupportTile(
            icon: Icons.phone_outlined,
            title: 'Phone Support',
            subtitle: '+91 7016638708',
            onTap: () => _launchUrl('tel:+917016638708'),
          ),
          const Divider(color: AppColors.surfaceHighlight),
          _buildSupportTile(
            icon: Icons.chat_bubble_outline,
            title: 'Live Chat (AI Coach)',
            subtitle: 'Available 24/7',
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AIChatScreen()));
            },
          ),
          const SizedBox(height: 32),
          const Text(
            'FAQ',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          _buildFaqTile('How do I reset my password?', 'Go to Privacy & Security > Change Password and use the OTP sent to your email to verify and reset.'),
          _buildFaqTile('How are calories calculated?', 'Calories are calculated dynamically based on your physical stats (height, weight, age) combined with the intensity and duration of your completed workouts.'),
          _buildFaqTile('Can I sync with my smartwatch?', 'Currently, smartwatch sync is in beta. Navigate to settings to link Google Fit or Apple Health.'),
        ],
      ),
    );
  }

  Widget _buildSupportTile({required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.white),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
      onTap: onTap,
    );
  }

  Widget _buildFaqTile(String question, String answer) {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      iconColor: AppColors.primary,
      collapsedIconColor: AppColors.textSecondary,
      title: Text(question, style: const TextStyle(fontWeight: FontWeight.bold)),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Text(
            answer,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}
