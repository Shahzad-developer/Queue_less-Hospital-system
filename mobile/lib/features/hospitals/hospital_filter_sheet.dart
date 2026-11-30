import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../providers/hospital_provider.dart';

class HospitalFilterSheet extends ConsumerWidget {
  const HospitalFilterSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentRadius = ref.watch(searchRadiusProvider);

    final List<Map<String, dynamic>> options = [
      {'label': '5 km radius', 'value': AppConfig.radius5km},
      {'label': '10 km radius (Default)', 'value': AppConfig.radius10km},
      {'label': '25 km radius', 'value': AppConfig.radius25km},
      {'label': '50 km radius', 'value': AppConfig.radius50km},
    ];

    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Search Filters', style: AppTypography.titleLarge),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Search Radius from Location:', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...options.map((opt) {
            final isSelected = currentRadius == opt['value'];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: ListTile(
                title: Text(opt['label'], style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.primary) : null,
                onTap: () {
                  ref.read(searchRadiusProvider.notifier).state = opt['value'];
                  Navigator.pop(context);
                },
              ),
            );
          }),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
