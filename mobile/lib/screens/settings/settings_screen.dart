import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../features/notifications/notification_permission_sheet.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotifications = true;
  bool _turnApproachingAlert = true;
  int _searchRadius = AppConstants.defaultRadiusMeters;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          const Text('Discovery Preferences', style: AppTypography.titleMedium),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Default Search Radius', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: _searchRadius,
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 5000, child: Text('5 km radius')),
                      DropdownMenuItem(value: 10000, child: Text('10 km radius (Default)')),
                      DropdownMenuItem(value: 25000, child: Text('25 km radius')),
                      DropdownMenuItem(value: 50000, child: Text('50 km radius')),
                    ],
                    onChanged: (val) {
                      if (val != null) setState(() => _searchRadius = val);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Notifications', style: AppTypography.titleMedium),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.tune_rounded, color: AppColors.primary),
                  title: const Text('Notification Preferences'),
                  subtitle: const Text('Customize queue, turn-called, and hospital alerts'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/notification-preferences'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined, color: AppColors.primary),
                  title: const Text('Device Push Permissions'),
                  subtitle: const Text('Manage OS-level notification authorization'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => NotificationPermissionSheet.show(context),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Push Notifications'),
                  subtitle: const Text('Receive alerts for ticket status changes'),
                  value: _pushNotifications,
                  activeColor: AppColors.primary,
                  onChanged: (val) => setState(() => _pushNotifications = val),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Turn Approaching Alert'),
                  subtitle: const Text('Notify when only 2-3 patients remain before you'),
                  value: _turnApproachingAlert,
                  activeColor: AppColors.primary,
                  onChanged: (val) => setState(() => _turnApproachingAlert = val),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('About QueueLess', style: AppTypography.titleMedium),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: const [
                ListTile(
                  title: Text('Version'),
                  trailing: Text('1.0.0+1', style: TextStyle(color: AppColors.textSecondary)),
                ),
                Divider(height: 1),
                ListTile(
                  title: Text('Hospital Data Provider'),
                  trailing: Text('OpenStreetMap / Overpass', style: TextStyle(color: AppColors.textSecondary)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
