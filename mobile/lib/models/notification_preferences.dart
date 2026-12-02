class UserNotificationPreferences {
  final String userId;
  final bool queueStatusAlerts;
  final bool ticketCalledAlerts;
  final bool waitingTimeAlerts;
  final bool hospitalAnnouncements;
  final bool generalAlerts;
  final bool pushEnabled;
  final bool emailEnabled;
  final bool smsEnabled;

  UserNotificationPreferences({
    required this.userId,
    this.queueStatusAlerts = true,
    this.ticketCalledAlerts = true,
    this.waitingTimeAlerts = true,
    this.hospitalAnnouncements = true,
    this.generalAlerts = true,
    this.pushEnabled = true,
    this.emailEnabled = false,
    this.smsEnabled = false,
  });

  factory UserNotificationPreferences.fromJson(Map<String, dynamic> json) {
    return UserNotificationPreferences(
      userId: json['user_id'] as String? ?? '',
      queueStatusAlerts: json['queue_status_alerts'] as bool? ?? true,
      ticketCalledAlerts: json['ticket_called_alerts'] as bool? ?? true,
      waitingTimeAlerts: json['waiting_time_alerts'] as bool? ?? true,
      hospitalAnnouncements: json['hospital_announcements'] as bool? ?? true,
      generalAlerts: json['general_alerts'] as bool? ?? true,
      pushEnabled: json['push_enabled'] as bool? ?? true,
      emailEnabled: json['email_enabled'] as bool? ?? false,
      smsEnabled: json['sms_enabled'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'queue_status_alerts': queueStatusAlerts,
      'ticket_called_alerts': ticketCalledAlerts,
      'waiting_time_alerts': waitingTimeAlerts,
      'hospital_announcements': hospitalAnnouncements,
      'general_alerts': generalAlerts,
      'push_enabled': pushEnabled,
      'email_enabled': emailEnabled,
      'sms_enabled': smsEnabled,
    };
  }

  UserNotificationPreferences copyWith({
    bool? queueStatusAlerts,
    bool? ticketCalledAlerts,
    bool? waitingTimeAlerts,
    bool? hospitalAnnouncements,
    bool? generalAlerts,
    bool? pushEnabled,
    bool? emailEnabled,
    bool? smsEnabled,
  }) {
    return UserNotificationPreferences(
      userId: userId,
      queueStatusAlerts: queueStatusAlerts ?? this.queueStatusAlerts,
      ticketCalledAlerts: ticketCalledAlerts ?? this.ticketCalledAlerts,
      waitingTimeAlerts: waitingTimeAlerts ?? this.waitingTimeAlerts,
      hospitalAnnouncements: hospitalAnnouncements ?? this.hospitalAnnouncements,
      generalAlerts: generalAlerts ?? this.generalAlerts,
      pushEnabled: pushEnabled ?? this.pushEnabled,
      emailEnabled: emailEnabled ?? this.emailEnabled,
      smsEnabled: smsEnabled ?? this.smsEnabled,
    );
  }
}
