class HospitalService {
  final String id;
  final String businessId;
  final String departmentId;
  final String name;
  final String? description;
  final int estimatedServiceMinutes;
  final bool isActive;

  const HospitalService({
    required this.id,
    required this.businessId,
    required this.departmentId,
    required this.name,
    this.description,
    required this.estimatedServiceMinutes,
    this.isActive = true,
  });

  factory HospitalService.fromJson(Map<String, dynamic> json) {
    return HospitalService(
      id: json['id'],
      businessId: json['business_id'],
      departmentId: json['department_id'],
      name: json['name'],
      description: json['description'],
      estimatedServiceMinutes: json['estimated_service_minutes'] ?? 15,
      isActive: json['is_active'] ?? true,
    );
  }
}
