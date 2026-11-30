import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../models/hospital.dart';
import '../../providers/hospital_provider.dart';
import '../../providers/location_provider.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/app_error_widget.dart';
import '../../shared/widgets/app_loading_indicator.dart';
import '../../shared/widgets/hospital_card.dart';
import 'hospital_filter_sheet.dart';

class HospitalListScreen extends ConsumerWidget {
  const HospitalListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hospitalsAsync = ref.watch(hospitalListProvider);
    final locationAsync = ref.watch(locationProvider);
    final radius = ref.watch(searchRadiusProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Nearby Hospitals'),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (_) => const HospitalFilterSheet(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.map_outlined),
            onPressed: () => context.push('/map'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Sub-header displaying current search location & radius
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppColors.primaryLight.withOpacity(0.5),
            child: Row(
              children: [
                const Icon(Icons.my_location, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${locationAsync.value?.description ?? "GPS Location"} (${(radius / 1000).round()} km radius)',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryDark),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  onPressed: () => ref.refresh(hospitalListProvider),
                  child: const Text('Refresh', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),

          // Main hospital list
          Expanded(
            child: hospitalsAsync.when(
              loading: () => const AppLoadingIndicator(
                message: 'Querying OpenStreetMap for genuine hospitals within selected radius...',
              ),
              error: (err, _) => AppErrorWidget(
                message: err.toString(),
                onRetry: () => ref.refresh(hospitalListProvider),
              ),
              data: (hospitals) {
                if (hospitals.isEmpty) {
                  return AppEmptyState(
                    title: 'No Hospitals Found',
                    message:
                        'No genuine hospitals were found within ${(radius / 1000).round()} km. Try expanding the search radius.',
                    icon: Icons.local_hospital_outlined,
                    action: ElevatedButton(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          builder: (_) => const HospitalFilterSheet(),
                        );
                      },
                      child: const Text('Adjust Search Radius'),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.refresh(hospitalListProvider);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: hospitals.length,
                    itemBuilder: (context, index) {
                      final hospital = hospitals[index];
                      return HospitalCard(
                        hospital: hospital,
                        onTap: () {
                          context.push('/hospitals/details', extra: hospital);
                        },
                        onQueueTap: hospital.isQueueLessRegistered
                            ? () {
                                context.push('/queue/departments', extra: hospital);
                              }
                            : null,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
