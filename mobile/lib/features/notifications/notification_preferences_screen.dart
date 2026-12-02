import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/notification_preferences.dart';
import '../../services/notification_service.dart';

class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() => _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState extends State<NotificationPreferencesScreen> {
  final NotificationService _service = NotificationService();
  bool _isLoading = true;
  bool _isSaving = false;
  UserNotificationPreferences? _prefs;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    setState(() => _isLoading = true);
    final prefs = await _service.getPreferences();
    if (mounted) {
      setState(() {
        _prefs = prefs;
        _isLoading = false;
      });
    }
  }

  Future<void> _togglePreference(UserNotificationPreferences newPrefs) async {
    setState(() {
      _prefs = newPrefs;
      _isSaving = true;
    });

    final updated = await _service.updatePreferences(newPrefs);
    if (mounted) {
      setState(() {
        if (updated != null) _prefs = updated;
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Preferences'),
        actions: [
          if (_isSaving)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Master Push Toggle Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.notifications_active_rounded, color: AppColors.primary),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Push Notifications',
                              style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Receive alerts on your lock screen & notification tray',
                              style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: _prefs?.pushEnabled ?? true,
                        activeColor: AppColors.primary,
                        onChanged: (val) {
                          if (_prefs != null) {
                            _togglePreference(_prefs!.copyWith(pushEnabled: val));
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Category Section Header
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 8),
                  child: Text(
                    'Queue & Hospital Categories',
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                // Category switches container
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      _buildSwitchTile(
                        icon: Icons.campaign_rounded,
                        title: 'Ticket Called Alerts',
                        subtitle: 'Crucial alerts when staff calls your number to a counter',
                        value: _prefs?.ticketCalledAlerts ?? true,
                        enabled: _prefs?.pushEnabled ?? true,
                        onChanged: (val) {
                          if (_prefs != null) {
                            _togglePreference(_prefs!.copyWith(ticketCalledAlerts: val));
                          }
                        },
                      ),
                      const Divider(height: 1),
                      _buildSwitchTile(
                        icon: Icons.access_time_filled_rounded,
                        title: 'Waiting Time Updates',
                        subtitle: 'Significant changes to your estimated consultation time',
                        value: _prefs?.waitingTimeAlerts ?? true,
                        enabled: _prefs?.pushEnabled ?? true,
                        onChanged: (val) {
                          if (_prefs != null) {
                            _togglePreference(_prefs!.copyWith(waitingTimeAlerts: val));
                          }
                        },
                      ),
                      const Divider(height: 1),
                      _buildSwitchTile(
                        icon: Icons.alt_route_rounded,
                        title: 'Queue Lifecycle Status',
                        subtitle: 'Notifies when queues pause, resume, or confirm tickets',
                        value: _prefs?.queueStatusAlerts ?? true,
                        enabled: _prefs?.pushEnabled ?? true,
                        onChanged: (val) {
                          if (_prefs != null) {
                            _togglePreference(_prefs!.copyWith(queueStatusAlerts: val));
                          }
                        },
                      ),
                      const Divider(height: 1),
                      _buildSwitchTile(
                        icon: Icons.local_hospital_rounded,
                        title: 'Hospital Announcements',
                        subtitle: 'Operating schedule changes and public health advisories',
                        value: _prefs?.hospitalAnnouncements ?? true,
                        enabled: _prefs?.pushEnabled ?? true,
                        onChanged: (val) {
                          if (_prefs != null) {
                            _togglePreference(_prefs!.copyWith(hospitalAnnouncements: val));
                          }
                        },
                      ),
                      const Divider(height: 1),
                      _buildSwitchTile(
                        icon: Icons.security_rounded,
                        title: 'General & Security Alerts',
                        subtitle: 'Password resets and login activity notifications',
                        value: _prefs?.generalAlerts ?? true,
                        enabled: _prefs?.pushEnabled ?? true,
                        onChanged: (val) {
                          if (_prefs != null) {
                            _togglePreference(_prefs!.copyWith(generalAlerts: val));
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // In-App History Note
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded, color: Colors.blue.shade700, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Disabling push alerts does not delete your in-app notification history. You can always view past notifications in the Notification Center.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue.shade900,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required bool enabled,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: enabled ? AppColors.primary : Colors.grey, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: enabled ? AppColors.textPrimary : Colors.grey,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: enabled ? AppColors.textSecondary : Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeColor: AppColors.primary,
            onChanged: enabled ? onChanged : null,
          ),
        ],
      ),
    );
  }
}
