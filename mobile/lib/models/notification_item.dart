import 'package:flutter/material.dart';

enum NotificationType {
  ticketCreated,
  turnApproaching,
  ticketCalled,
  serviceStarted,
  serviceCompleted,
  ticketCancelled,
  ticketNoshow,
  queueDelayed,
  queuePaused,
  queueResumed,
  queueClosed,
  announcement,
  securityAlert,
  unknown,
}

class NotificationItem {
  final String id;
  final String userId;
  final String? businessId;
  final String? ticketId;
  final String title;
  final String body;
  final NotificationType type;
  final String deliveryStatus;
  final bool isRead;
  final DateTime? readAt;
  final String priority;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;

  NotificationItem({
    required this.id,
    required this.userId,
    this.businessId,
    this.ticketId,
    required this.title,
    required this.body,
    required this.type,
    required this.deliveryStatus,
    required this.isRead,
    this.readAt,
    this.priority = 'normal',
    this.metadata = const {},
    required this.createdAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    NotificationType parseType(String? val) {
      switch (val) {
        case 'ticket_created':
          return NotificationType.ticketCreated;
        case 'turn_approaching':
          return NotificationType.turnApproaching;
        case 'ticket_called':
          return NotificationType.ticketCalled;
        case 'service_started':
          return NotificationType.serviceStarted;
        case 'service_completed':
          return NotificationType.serviceCompleted;
        case 'ticket_cancelled':
          return NotificationType.ticketCancelled;
        case 'ticket_noshow':
          return NotificationType.ticketNoshow;
        case 'queue_delayed':
          return NotificationType.queueDelayed;
        case 'queue_paused':
          return NotificationType.queuePaused;
        case 'queue_resumed':
          return NotificationType.queueResumed;
        case 'queue_closed':
          return NotificationType.queueClosed;
        case 'announcement':
          return NotificationType.announcement;
        case 'security_alert':
          return NotificationType.securityAlert;
        default:
          return NotificationType.unknown;
      }
    }

    return NotificationItem(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      businessId: json['business_id'] as String?,
      ticketId: json['ticket_id'] as String?,
      title: json['title'] as String? ?? 'QueueLess Alert',
      body: json['body'] as String? ?? '',
      type: parseType(json['notification_type'] as String?),
      deliveryStatus: json['delivery_status'] as String? ?? 'pending',
      isRead: json['is_read'] as bool? ?? false,
      readAt: json['read_at'] != null ? DateTime.tryParse(json['read_at']) : null,
      priority: json['priority'] as String? ?? 'normal',
      metadata: json['metadata'] is Map<String, dynamic>
          ? json['metadata'] as Map<String, dynamic>
          : {},
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'business_id': businessId,
      'ticket_id': ticketId,
      'title': title,
      'body': body,
      'notification_type': type.name,
      'delivery_status': deliveryStatus,
      'is_read': isRead,
      'read_at': readAt?.toIso8601String(),
      'priority': priority,
      'metadata': metadata,
      'created_at': createdAt.toIso8601String(),
    };
  }

  IconData get icon {
    switch (type) {
      case NotificationType.ticketCalled:
        return Icons.campaign_rounded;
      case NotificationType.turnApproaching:
        return Icons.timer_outlined;
      case NotificationType.ticketCreated:
        return Icons.confirmation_number_outlined;
      case NotificationType.serviceStarted:
        return Icons.play_circle_outline_rounded;
      case NotificationType.serviceCompleted:
        return Icons.check_circle_outline_rounded;
      case NotificationType.ticketCancelled:
      case NotificationType.ticketNoshow:
        return Icons.cancel_outlined;
      case NotificationType.queueDelayed:
      case NotificationType.queuePaused:
        return Icons.hourglass_empty_rounded;
      case NotificationType.queueResumed:
        return Icons.replay_rounded;
      case NotificationType.announcement:
        return Icons.announcement_outlined;
      case NotificationType.securityAlert:
        return Icons.security_rounded;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  Color get iconColor {
    switch (type) {
      case NotificationType.ticketCalled:
        return Colors.amber.shade700;
      case NotificationType.serviceCompleted:
        return const Color(0xFF10B981);
      case NotificationType.ticketCancelled:
      case NotificationType.ticketNoshow:
        return Colors.red.shade600;
      case NotificationType.turnApproaching:
      case NotificationType.queueDelayed:
        return Colors.orange.shade600;
      case NotificationType.announcement:
        return Colors.blue.shade600;
      default:
        return const Color(0xFF0284C7);
    }
  }
}
