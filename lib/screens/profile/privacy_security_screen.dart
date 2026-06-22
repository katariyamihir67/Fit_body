import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'change_password_screen.dart';

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({Key? key}) : super(key: key);

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  bool _shareData = false;
  bool _twoFactor = false;

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'Fit Body takes your privacy seriously.\n\n'
            '1. Data Collection\nWe collect your physical stats (weight, height) purely to calculate calories and fitness progress.\n\n'
            '2. Data Security\nAll your workouts and local history are stored securely on your device using encrypted shared preferences. We do not sell your personal data.\n\n'
            '3. Telemetry\nIf "Share Activity Data" is enabled, anonymous workout duration metrics may be used to improve app algorithms.\n\n'
            'Contact support@fitbodyapp.com for data deletion requests.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Accept & Close', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy & Security'),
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
          const Text(
            'Security',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.lock_outline, color: Colors.white),
            title: const Text('Change Password'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textSecondary),
            onTap: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangePasswordScreen()));
            },
          ),
          const Divider(color: AppColors.surfaceHighlight),
          SwitchListTile(
            title: const Text('Two-Factor Authentication', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Require a code when logging in', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            value: _twoFactor,
            activeThumbColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
            onChanged: (val) => setState(() => _twoFactor = val),
          ),
          const SizedBox(height: 32),
          const Text(
            'Privacy',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Share Activity Data', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Share workout stats anonymously for app improvements', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            value: _shareData,
            activeThumbColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
            onChanged: (val) => setState(() => _shareData = val),
          ),
          const Divider(color: AppColors.surfaceHighlight),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.description_outlined, color: Colors.white),
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textSecondary),
            onTap: _showPrivacyPolicy,
          ),
        ],
      ),
    );
  }
}
