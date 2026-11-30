import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

class LocationPermissionDialog extends StatelessWidget {
  final VoidCallback onGrant;
  final VoidCallback onSelectManual;

  const LocationPermissionDialog({
    super.key,
    required this.onGrant,
    required this.onSelectManual,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.location_on_rounded, color: AppColors.primary),
          SizedBox(width: 8),
          Text('Location Permission', style: AppTypography.titleLarge),
        ],
      ),
      content: const Text(
        'QueueLess requires your GPS location to discover genuine nearby hospitals using OpenStreetMap and compute precise distance estimates.\n\nYour location data is processed locally and never stored on remote servers without your authorization.',
        style: AppTypography.bodyMedium,
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            onSelectManual();
          },
          child: const Text('Choose Manually'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            onGrant();
          },
          child: const Text('Allow GPS Access'),
        ),
      ],
    );
  }
}
