class QueueModel {
  final String id;
  final String businessId;
  final String departmentId;
  final String serviceId;
  final String? counterId;
  final String queueName;
  final String prefix;
  final int currentTicketNumber;
  final int dailyCounter;
  final int averageServiceMinutes;
  final String status; // 'active', 'paused', 'closed'

  const QueueModel({
    required this.id,
    required this.businessId,
    required this.departmentId,
    required this.serviceId,
    this.counterId,
    required this.queueName,
    required this.prefix,
    required this.currentTicketNumber,
    required this.dailyCounter,
    required this.averageServiceMinutes,
    required this.status,
  });

  factory QueueModel.fromJson(Map<String, dynamic> json) {
    return QueueModel(
      id: json['id'],
      businessId: json['business_id'],
      departmentId: json['department_id'],
      serviceId: json['service_id'],
      counterId: json['counter_id'],
      queueName: json['queue_name'],
      prefix: json['prefix'] ?? 'A',
      currentTicketNumber: json['current_ticket_number'] ?? 0,
      dailyCounter: json['daily_counter'] ?? 0,
      averageServiceMinutes: json['average_service_minutes'] ?? 15,
      status: json['status'] ?? 'active',
    );
  }

  bool get isActive => status == 'active';
}
