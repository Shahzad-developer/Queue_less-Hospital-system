class Department {
  final String id;
  final String businessId;
  final String name;
  final String? description;
  final bool isActive;

  const Department({
    required this.id,
    required this.businessId,
    required this.name,
    this.description,
    this.isActive = true,
  });

  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(
      id: json['id'],
      businessId: json['business_id'],
      name: json['name'],
      description: json['description'],
      isActive: json['is_active'] ?? true,
    );
  }
}
