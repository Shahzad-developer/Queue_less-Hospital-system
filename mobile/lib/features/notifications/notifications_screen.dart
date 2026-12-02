import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/notification_item.dart';
import '../../services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  final NotificationService _service = NotificationService();
  late TabController _tabController;

  bool _isLoading = true;
  List<NotificationItem> _notifications = [];
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadNotifications();
    _service.startRealtimeSubscription();

    // Listen to real-time unread count changes
    _service.unreadCountStream.listen((count) {
      if (mounted) {
        setState(() => _unreadCount = count);
        _loadNotifications(silent: true);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadNotifications({bool silent = false}) async {
    if (!silent) setState(() => _isLoading = true);
    final items = await _service.getNotifications();
    final count = await _service.refreshUnreadCount();

    if (mounted) {
      setState(() {
        _notifications = items;
        _unreadCount = count;
        _isLoading = false;
      });
    }
  }

  Future<void> _markAllAsRead() async {
    await _service.markAllAsRead();
    await _loadNotifications(silent: true);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All notifications marked as read.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _handleNotificationTap(NotificationItem item) async {
    if (!item.isRead) {
      await _service.markAsRead(item.id);
      _loadNotifications(silent: true);
    }

    if (!mounted) return;

    // Navigate to appropriate deep link based on payload
    if (item.ticketId != null && item.ticketId!.isNotEmpty) {
      if (item.type == NotificationType.ticketCalled ||
          item.type == NotificationType.serviceStarted ||
          item.type == NotificationType.turnApproaching) {
        context.push('/tickets/tracking', extra: item.ticketId);
        return;
      } else {
        context.push('/tickets/history');
        return;
      }
    }

    if (item.type == NotificationType.announcement) {
      context.push('/hospitals');
    }
  }

  List<NotificationItem> _getFilteredNotifications(int tabIndex) {
    switch (tabIndex) {
      case 1: // Queue Alerts only
        return _notifications.where((n) =>
            n.type == NotificationType.ticketCalled ||
            n.type == NotificationType.ticketCreated ||
            n.type == NotificationType.turnApproaching ||
            n.type == NotificationType.serviceStarted ||
            n.type == NotificationType.serviceCompleted ||
            n.type == NotificationType.ticketCancelled ||
            n.type == NotificationType.ticketNoshow ||
            n.type == NotificationType.queueDelayed ||
            n.type == NotificationType.queuePaused ||
            n.type == NotificationType.queueResumed).toList();
      case 2: // Announcements & General
        return _notifications.where((n) =>
            n.type == NotificationType.announcement ||
            n.type == NotificationType.securityAlert ||
            n.type == NotificationType.unknown).toList();
      default:
        return _notifications;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Notifications'),
            if (_unreadCount > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$_unreadCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.done_all_rounded),
            tooltip: 'Mark all as read',
            onPressed: _unreadCount > 0 ? _markAllAsRead : null,
          ),
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Notification preferences',
            onPressed: () => context.push('/notification-preferences'),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey.shade600,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Queue Alerts'),
            Tab(text: 'Announcements'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildNotificationList(0),
                _buildNotificationList(1),
                _buildNotificationList(2),
              ],
            ),
    );
  }

  Widget _buildNotificationList(int tabIndex) {
    final list = _getFilteredNotifications(tabIndex);

    if (list.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _loadNotifications(silent: false),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 80),
            Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.notifications_off_outlined,
                  size: 48,
                  color: Colors.grey.shade400,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'No notifications found',
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                'You will receive live updates when joining virtual queues.',
                style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadNotifications(silent: false),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: list.length,
        separatorBuilder: (_, __) => const Divider(height: 1, indent: 68),
        itemBuilder: (context, index) {
          final item = list[index];
          final timeStr = DateFormat('h:mm a · MMM d').format(item.createdAt);

          return InkWell(
            onTap: () => _handleNotificationTap(item),
            child: Container(
              color: item.isRead ? Colors.transparent : AppColors.primaryLight.withOpacity(0.12),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Type Icon with subtle tint
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: item.iconColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(item.icon, color: item.iconColor, size: 22),
                  ),
                  const SizedBox(width: 14),

                  // Notification Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: TextStyle(
                                  fontWeight: item.isRead ? FontWeight.w600 : FontWeight.bold,
                                  fontSize: 14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            if (!item.isRead) ...[
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.body,
                          style: TextStyle(
                            fontSize: 13,
                            color: item.isRead ? AppColors.textSecondary : Colors.black87,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              timeStr,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade500,
                              ),
                            ),
                            if (item.ticketId != null) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: const Text(
                                  'Tap to view ticket',
                                  style: TextStyle(fontSize: 10, color: Colors.black87),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
