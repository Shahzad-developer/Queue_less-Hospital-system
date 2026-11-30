import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../models/hospital.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/hospital_provider.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/hospital_card.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    if (authState.value == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Saved Hospitals')),
        body: AppEmptyState(
          title: 'Sign In Required',
          message: 'Sign in to access your saved healthcare facilities across devices.',
          icon: Icons.favorite_border_rounded,
          action: ElevatedButton(
            onPressed: () => context.push('/login'),
            child: const Text('Sign In'),
          ),
        ),
      );
    }

    final favoriteIds = ref.watch(favoriteIdsProvider);
    final hospitalsAsync = ref.watch(hospitalListProvider);

    final allHospitals = hospitalsAsync.value ?? [];
    final favoriteHospitals = allHospitals
        .where((h) => h.queueLessBusinessId != null && favoriteIds.contains(h.queueLessBusinessId))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Hospitals')),
      body: favoriteHospitals.isEmpty
          ? AppEmptyState(
              title: 'No Saved Hospitals',
              message: 'Tap the heart icon on any hospital details page to save it for quick access.',
              icon: Icons.favorite_border_rounded,
              action: ElevatedButton(
                onPressed: () => context.go('/hospitals'),
                child: const Text('Discover Hospitals'),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favoriteHospitals.length,
              itemBuilder: (context, index) {
                final hospital = favoriteHospitals[index];
                return HospitalCard(
                  hospital: hospital,
                  onTap: () {
                    context.push('/hospitals/details', extra: hospital);
                  },
                );
              },
            ),
    );
  }
}
