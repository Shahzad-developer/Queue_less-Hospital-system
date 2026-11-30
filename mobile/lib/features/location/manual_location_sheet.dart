import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../services/location_service.dart';

class ManualLocationSheet extends StatelessWidget {
  final Function(LocationResult) onLocationSelected;

  const ManualLocationSheet({super.key, required this.onLocationSelected});

  @override
  Widget build(BuildContext context) {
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
              const Text('Select Discovery Area', style: AppTypography.titleLarge),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Choose a prominent medical district to query genuine hospitals nearby:',
            style: AppTypography.bodyMedium,
          ),
          const SizedBox(height: 16),
          ...LocationService.presetLocations.map(
            (loc) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.place_outlined, color: AppColors.primary),
                title: Text(loc.description, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                subtitle: Text('Lat: ${loc.latitude.toStringAsFixed(4)}, Lon: ${loc.longitude.toStringAsFixed(4)}'),
                onTap: () {
                  Navigator.pop(context);
                  onLocationSelected(loc);
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
