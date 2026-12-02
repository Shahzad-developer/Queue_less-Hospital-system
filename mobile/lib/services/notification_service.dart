import 'dart:async';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/notification_item.dart';
import '../models/notification_preferences.dart';

// Top-level background message handler required by FirebaseMessaging
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If needed, initialize Firebase in background isolate
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final SupabaseClient _supabase = Supabase.instance.client;
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  String? _currentFcmToken;
  StreamSubscription<RemoteMessage>? _foregroundSubscription;
  StreamSubscription<String>? _tokenRefreshSubscription;
  RealtimeChannel? _realtimeChannel;

  // Stream controller to broadcast unread count changes across app
  final _unreadCountController = StreamController<int>.broadcast();
  Stream<int> get unreadCountStream => _unreadCountController.stream;

  // Notification tap handler callback
  Function(String route, Map<String, dynamic> data)? onNotificationTap;

  /// Initialize Firebase Messaging, local channels, and event listeners
  Future<void> initialize({
    Function(String route, Map<String, dynamic> data)? onNotificationTap,
  }) async {
    if (_isInitialized) return;
    this.onNotificationTap = onNotificationTap;

    // 1. Initialize Flutter Local Notifications
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null) {
          _handlePayloadTap(response.payload!);
        }
      },
    );

    // 2. Create Android High Priority Notification Channel
    const androidChannel = AndroidNotificationChannel(
      'queueless_queue_alerts',
      'Queue & Counter Alerts',
      description: 'Crucial notifications when your turn approaches or staff calls your ticket.',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(androidChannel);

    // 3. Register Top-level Background Handler
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // 4. Handle Foreground Messages
    _foregroundSubscription = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showLocalNotification(message);
      refreshUnreadCount();
    });

    // 5. Handle Background Message Tap
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _dispatchRouteFromData(message.data);
    });

    // 6. Handle App Opened from Terminated State
    final initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      _dispatchRouteFromData(initialMessage.data);
    }

    // 7. Handle Token Refresh
    _tokenRefreshSubscription = _fcm.onTokenRefresh.listen((String newToken) {
      _currentFcmToken = newToken;
      _syncTokenToSupabase(newToken);
    });

    _isInitialized = true;
  }

  /// Request Notification Permissions from OS
  Future<NotificationSettings> requestPermission() async {
    final settings = await _fcm.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: true,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      await registerDevice();
    }

    return settings;
  }

  /// Fetch FCM Token and register device in Supabase
  Future<String?> registerDevice() async {
    try {
      _currentFcmToken = await _fcm.getToken();
      if (_currentFcmToken != null) {
        await _syncTokenToSupabase(_currentFcmToken!);
      }
      return _currentFcmToken;
    } catch (_) {
      return null;
    }
  }

  /// Sync device token using Supabase RPC register_device_token
  Future<void> _syncTokenToSupabase(String token) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    final platform = Platform.isAndroid
        ? 'android'
        : (Platform.isIOS ? 'ios' : 'web');

    try {
      await _supabase.rpc('register_device_token', params: {
        'p_device_token': token,
        'p_platform': platform,
      });
    } catch (_) {}
  }

  /// Remove Device Token on Sign Out
  Future<void> unregisterDevice() async {
    if (_currentFcmToken != null) {
      try {
        await _supabase.rpc('remove_device_token', params: {
          'p_device_token': _currentFcmToken!,
        });
      } catch (_) {}
    }
    _stopRealtimeSubscription();
  }

  /// Show local heads-up notification when app is in foreground
  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final androidDetails = const AndroidNotificationDetails(
      'queueless_queue_alerts',
      'Queue & Counter Alerts',
      channelDescription: 'Crucial notifications when your turn approaches or staff calls your ticket.',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final payloadString = message.data.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');

    await _localNotifications.show(
      message.hashCode,
      notification.title,
      notification.body,
      notificationDetails,
      payload: payloadString,
    );
  }

  void _handlePayloadTap(String payload) {
    final data = <String, dynamic>{};
    for (final pair in payload.split('&')) {
      final parts = pair.split('=');
      if (parts.length == 2) {
        data[parts[0]] = parts[1];
      }
    }
    _dispatchRouteFromData(data);
  }

  void _dispatchRouteFromData(Map<String, dynamic> data) {
    final notifType = data['notification_type'] as String?;
    final ticketId = data['ticket_id'] as String?;

    String route = '/notifications';

    if (ticketId != null && ticketId.isNotEmpty) {
      if (notifType == 'ticket_called' ||
          notifType == 'service_started' ||
          notifType == 'turn_approaching') {
        route = '/tickets/tracking';
      } else if (notifType == 'ticket_created' ||
          notifType == 'service_completed' ||
          notifType == 'ticket_cancelled' ||
          notifType == 'ticket_noshow') {
        route = '/tickets/history';
      }
    } else if (notifType == 'announcement') {
      route = '/hospitals';
    }

    onNotificationTap?.call(route, data);
  }

  // ================= NOTIFICATION DATA ACCESS & REALTIME =================

  /// Start Realtime subscription to public.notifications table
  void startRealtimeSubscription() {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    _stopRealtimeSubscription();

    _realtimeChannel = _supabase
        .channel('realtime_user_notifications_$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) {
            refreshUnreadCount();
          },
        )
        .subscribe();

    refreshUnreadCount();
  }

  void _stopRealtimeSubscription() {
    if (_realtimeChannel != null) {
      _supabase.removeChannel(_realtimeChannel!);
      _realtimeChannel = null;
    }
  }

  /// Get Unread Notification Count
  Future<int> refreshUnreadCount() async {
    try {
      final res = await _supabase.rpc('get_unread_notification_count');
      final count = res is int ? res : (int.tryParse(res.toString()) ?? 0);
      _unreadCountController.add(count);
      return count;
    } catch (_) {
      return 0;
    }
  }

  /// Fetch Notifications with pagination
  Future<List<NotificationItem>> getNotifications({int limit = 50, int offset = 0}) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return [];

    try {
      final res = await _supabase
          .from('notifications')
          .select('*')
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (res as List)
          .map((json) => NotificationItem.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Mark single notification as read
  Future<bool> markAsRead(String notificationId) async {
    try {
      final res = await _supabase.rpc('mark_notification_read', params: {
        'p_notification_id': notificationId,
      });
      refreshUnreadCount();
      return res as bool? ?? true;
    } catch (_) {
      return false;
    }
  }

  /// Mark all notifications as read
  Future<int> markAllAsRead() async {
    try {
      final res = await _supabase.rpc('mark_all_notifications_read');
      refreshUnreadCount();
      return res as int? ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// Get User Notification Preferences
  Future<UserNotificationPreferences> getPreferences() async {
    try {
      final res = await _supabase.rpc('get_user_notification_preferences');
      if (res is Map<String, dynamic>) {
        return UserNotificationPreferences.fromJson(res);
      }
      return UserNotificationPreferences(userId: _supabase.auth.currentUser?.id ?? '');
    } catch (_) {
      return UserNotificationPreferences(userId: _supabase.auth.currentUser?.id ?? '');
    }
  }

  /// Update User Notification Preferences
  Future<UserNotificationPreferences?> updatePreferences(UserNotificationPreferences prefs) async {
    try {
      final res = await _supabase.rpc('update_user_notification_preferences', params: {
        'p_queue_status': prefs.queueStatusAlerts,
        'p_ticket_called': prefs.ticketCalledAlerts,
        'p_waiting_time': prefs.waitingTimeAlerts,
        'p_announcements': prefs.hospitalAnnouncements,
        'p_general': prefs.generalAlerts,
        'p_push_enabled': prefs.pushEnabled,
        'p_email_enabled': prefs.emailEnabled,
        'p_sms_enabled': prefs.smsEnabled,
      });

      if (res is Map<String, dynamic>) {
        return UserNotificationPreferences.fromJson(res);
      }
      return prefs;
    } catch (_) {
      return null;
    }
  }

  void dispose() {
    _foregroundSubscription?.cancel();
    _tokenRefreshSubscription?.cancel();
    _stopRealtimeSubscription();
    _unreadCountController.close();
  }
}
