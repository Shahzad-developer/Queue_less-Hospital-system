import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/department.dart';
import '../../models/hospital.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ticket_provider.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_widget.dart';
import '../../shared/widgets/app_loading_indicator.dart';

class DepartmentSelectScreen extends ConsumerStatefulWidget {
  final Hospital hospital;

  const DepartmentSelectScreen({super.key, required this.hospital});

  @override
  ConsumerState<DepartmentSelectScreen> createState() => _DepartmentSelectScreenState();
}

class _DepartmentSelectScreenState extends ConsumerState<DepartmentSelectScreen> {
  late Future<List<Department>> _departmentsFuture;

  @override
  void initState() {
    super.initState();
    final repo = ref.read(queueRepositoryProvider);
    _departmentsFuture = repo.getDepartments(widget.hospital.queueLessBusinessId ?? widget.hospital.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Department'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.primaryLight.withOpacity(0.4),
            child: Row(
              children: [
                const Icon(Icons.local_hospital, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.hospital.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const Text('Choose the medical division you need service at', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Department>>(
              future: _departmentsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const AppLoadingIndicator(message: 'Loading hospital departments...');
                }
                if (snapshot.hasError) {
                  return AppErrorWidget(
                    message: snapshot.error.toString(),
                    onRetry: () {
                      setState(() {
                        final repo = ref.read(queueRepositoryProvider);
                        _departmentsFuture = repo.getDepartments(widget.hospital.queueLessBusinessId ?? widget.hospital.id);
                      });
                    },
                  );
                }

                final departments = snapshot.data ?? [];
                if (departments.isEmpty) {
                  return AppEmptyState(
                    title: 'No Active Departments',
                    message: '${widget.hospital.name} has not published active departments today.',
                    icon: Icons.meeting_room_outlined,
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: departments.length,
                  itemBuilder: (context, index) {
                    final dept = departments[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.business_rounded, color: AppColors.primary),
                        ),
                        title: Text(dept.name, style: AppTypography.titleMedium),
                        subtitle: dept.description != null ? Text(dept.description!) : null,
                        trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
                        onTap: () {
                          context.push(
                            '/queue/services',
                            extra: {
                              'hospital': widget.hospital,
                              'department': dept,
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
