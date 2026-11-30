enum TicketStatus {
  waiting,
  called,
  serving,
  completed,
  cancelled,
  skipped,
  noShow;

  static TicketStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'waiting':
        return TicketStatus.waiting;
      case 'called':
        return TicketStatus.called;
      case 'serving':
        return TicketStatus.serving;
      case 'completed':
        return TicketStatus.completed;
      case 'cancelled':
        return TicketStatus.cancelled;
      case 'skipped':
        return TicketStatus.skipped;
      case 'no_show':
      case 'noshow':
        return TicketStatus.noShow;
      default:
        return TicketStatus.waiting;
    }
  }

  String get displayName {
    switch (this) {
      case TicketStatus.waiting:
        return 'Waiting';
      case TicketStatus.called:
        return 'Called';
      case TicketStatus.serving:
        return 'Serving';
      case TicketStatus.completed:
        return 'Completed';
      case TicketStatus.cancelled:
        return 'Cancelled';
      case TicketStatus.skipped:
        return 'Skipped';
      case TicketStatus.noShow:
        return 'No Show';
    }
  }
}

class QueueTicket {
  final String id;
  final String businessId;
  final String queueId;
  final String customerId;
  final String ticketNumber;
  final int queuePositionNumber;
  final TicketStatus status;
  final int estimatedWaitMinutes;
  final int waitingAhead;
  final String? counterName;
  final String? hospitalName;
  final String? queueName;
  final DateTime joinedAt;
  final DateTime? calledAt;
  final DateTime? servingStartedAt;
  final DateTime? completedAt;

  const QueueTicket({
    required this.id,
    required this.businessId,
    required this.queueId,
    required this.customerId,
    required this.ticketNumber,
    required this.queuePositionNumber,
    required this.status,
    required this.estimatedWaitMinutes,
    this.waitingAhead = 0,
    this.counterName,
    this.hospitalName,
    this.queueName,
    required this.joinedAt,
    this.calledAt,
    this.servingStartedAt,
    this.completedAt,
  });

  factory QueueTicket.fromJson(Map<String, dynamic> json) {
    return QueueTicket(
      id: json['ticket_id'] ?? json['id'] ?? '',
      businessId: json['business_id'] ?? '',
      queueId: json['queue_id'] ?? '',
      customerId: json['customer_id'] ?? '',
      ticketNumber: json['ticket_number'] ?? '',
      queuePositionNumber: (json['position'] ?? json['queue_position_number'] ?? 0) as int,
      status: TicketStatus.fromString(json['status'] ?? 'waiting'),
      estimatedWaitMinutes: (json['estimated_wait_minutes'] ?? 0) as int,
      waitingAhead: (json['waiting_ahead'] ?? 0) as int,
      counterName: json['counter_name'],
      hospitalName: json['hospital_name'],
      queueName: json['queue_name'],
      joinedAt: json['joined_at'] != null ? DateTime.parse(json['joined_at']) : DateTime.now(),
      calledAt: json['called_at'] != null ? DateTime.parse(json['called_at']) : null,
      servingStartedAt: json['serving_started_at'] != null ? DateTime.parse(json['serving_started_at']) : null,
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at']) : null,
    );
  }

  bool get isActive =>
      status == TicketStatus.waiting ||
      status == TicketStatus.called ||
      status == TicketStatus.serving;
}
