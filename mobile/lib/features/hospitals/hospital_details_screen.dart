import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/distance_calculator.dart';
import '../../models/hospital.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';

class HospitalDetailsScreen extends ConsumerWidget {
  final Hospital hospital;

  const HospitalDetailsScreen({super.key, required this.hospital});

  Future<void> _openDirections() async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${hospital.latitude},${hospital.longitude}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _callPhone(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteIds = ref.watch(favoriteIdsProvider);
    final authState = ref.watch(authProvider);
    final bool isFavorite = hospital.queueLessBusinessId != null &&
        favoriteIds.contains(hospital.queueLessBusinessId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hospital Details'),
        actions: [
          if (hospital.isQueueLessRegistered)
            IconButton(
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? AppColors.error : null,
              ),
              onPressed: () {
                if (authState.value == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please sign in to save favorite hospitals.')),
                  );
                } else if (hospital.queueLessBusinessId != null) {
                  ref.read(favoriteIdsProvider.notifier).toggleFavorite(hospital.queueLessBusinessId!);
                }
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: hospital.isQueueLessRegistered
                        ? const Color(0xFFDCFCE7)
                        : AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.local_hospital_rounded,
                    color: hospital.isQueueLessRegistered
                        ? const Color(0xFF15803D)
                        : AppColors.primary,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(hospital.name, style: AppTypography.titleLarge),
                      const SizedBox(height: 4),
                      Text(
                        'Distance: ${DistanceCalculator.formatDistance(hospital.distanceKm)}',
                        style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // QueueLess Virtual Queue Banner (if verified partner)
            if (hospital.isQueueLessRegistered) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.verified_rounded, color: Color(0xFF16A34A)),
                        SizedBox(width: 8),
                        Text(
                          'Verified QueueLess Partner',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF166534)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Virtual queuing is available at this hospital. Join the queue remotely and arrive right before your turn.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF14532D)),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        context.push('/queue/departments', extra: hospital);
                      },
                      icon: const Icon(Icons.confirmation_number_outlined),
                      label: const Text('Select Service & Join Queue'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Hospital Details Section
            const Text('Hospital Information', style: AppTypography.titleMedium),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildDetailRow(
                      Icons.location_on_outlined,
                      'Address',
                      hospital.address ?? 'Address not specified in map records',
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      Icons.phone_outlined,
                      'Phone',
                      hospital.phone ?? 'Phone number not available',
                      isActionable: hospital.phone != null,
                      onTap: hospital.phone != null ? () => _callPhone(hospital.phone!) : null,
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      Icons.schedule_outlined,
                      'Opening Hours',
                      hospital.openingHours ?? 'Standard emergency & hospital hours',
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      Icons.info_outline,
                      'Data Source',
                      '${hospital.dataSource} (Fetched ${hospital.lastFetched.hour}:${hospital.lastFetched.minute.toString().padLeft(2, '0')})',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Navigation CTA
            ElevatedButton.icon(
              onPressed: _openDirections,
              icon: const Icon(Icons.navigation_outlined),
              label: const Text('Get Directions (Google / Apple Maps)'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String title, String value, {bool isActionable = false, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.labelSmall),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    color: isActionable ? AppColors.primary : AppColors.textPrimary,
                    fontWeight: isActionable ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          if (isActionable) const Icon(Icons.chevron_right, size: 18, color: AppColors.primary),
        ],
      ),
    );
  }
}
