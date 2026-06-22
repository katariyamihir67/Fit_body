import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _workoutReminders = true;
  bool _alertNotifications = true;
  bool _contactAlerts = true;
  bool _appUpdates = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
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
            'Manage Alerts',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          _buildSwitchTile('Workout Reminders', 'Get notified when it\'s time for your scheduled workout', _workoutReminders, (val) => setState(() => _workoutReminders = val)),
          const Divider(color: AppColors.surfaceHighlight),
          _buildSwitchTile('Alert Notifications', 'Receive critical alerts regarding your fitness goals', _alertNotifications, (val) => setState(() => _alertNotifications = val)),
          const Divider(color: AppColors.surfaceHighlight),
          _buildSwitchTile('Customer Contact Alerts', 'Stay in contact regarding important app notifications', _contactAlerts, (val) => setState(() => _contactAlerts = val)),
          const Divider(color: AppColors.surfaceHighlight),
          _buildSwitchTile('App Updates', 'Get notified when new workouts or features are available', _appUpdates, (val) => setState(() => _appUpdates = val)),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
      value: value,
      activeThumbColor: AppColors.primary,
      contentPadding: EdgeInsets.zero,
      onChanged: onChanged,
    );
  }
}
