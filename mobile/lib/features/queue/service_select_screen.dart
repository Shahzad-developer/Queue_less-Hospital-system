import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/department.dart';
import '../../models/hospital.dart';
import '../../models/service.dart';
import '../../providers/ticket_provider.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_widget.dart';
import '../../shared/widgets/app_loading_indicator.dart';

class ServiceSelectScreen extends ConsumerStatefulWidget {
  final Hospital hospital;
  final Department department;

  const ServiceSelectScreen({
    super.key,
    required this.hospital,
    required this.department,
  });

  @override
  ConsumerState<ServiceSelectScreen> createState() => _ServiceSelectScreenState();
}

class _ServiceSelectScreenState extends ConsumerState<ServiceSelectScreen> {
  late Future<List<HospitalService>> _servicesFuture;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(queueRepositoryProvider);
    _servicesFuture = repo.getServices(
      businessId: widget.hospital.queueLessBusinessId ?? widget.hospital.id,
      departmentId: widget.department.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Service')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.primaryLight.withOpacity(0.4),
            child: Row(
              children: [
                const Icon(Icons.medical_services_outlined, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${widget.hospital.name} > ${widget.department.name}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const Text('Choose the medical consultation or procedure',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<HospitalService>>(
              future: _servicesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const AppLoadingIndicator(message: 'Loading services...');
                }
                if (snapshot.hasError) {
                  return AppErrorWidget(message: snapshot.error.toString());
                }

                final services = snapshot.data ?? [];
                if (services.isEmpty) {
                  return AppEmptyState(
                    title: 'No Services Listed',
                    message: 'No active services in ${widget.department.name}.',
                    icon: Icons.list_alt_rounded,
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: services.length,
                  itemBuilder: (context, index) {
                    final svc = services[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.stethoscope, color: AppColors.primary),
                        ),
                        title: Text(svc.name, style: AppTypography.titleMedium),
                        subtitle: Text(
                          'Estimated duration: ~${svc.estimatedServiceMinutes} min',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                        trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
                        onTap: () {
                          context.push(
                            '/queue/confirm',
                            extra: {
                              'hospital': widget.hospital,
                              'department': widget.department,
                              'service': svc,
                            },
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
