import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/hospital_provider.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/hospital_card.dart';

class HospitalSearchScreen extends ConsumerWidget {
  const HospitalSearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredHospitals = ref.watch(filteredHospitalsProvider);
    final currentQuery = ref.watch(searchQueryProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search hospital by name...',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
          ),
          onChanged: (val) {
            ref.read(searchQueryProvider.notifier).state = val;
          },
        ),
        actions: [
          if (currentQuery.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                ref.read(searchQueryProvider.notifier).state = '';
              },
            ),
        ],
      ),
      body: filteredHospitals.isEmpty
          ? AppEmptyState(
              title: 'No Matching Hospitals',
              message: 'No hospitals match "$currentQuery" within your search radius.',
              icon: Icons.search_off_rounded,
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: filteredHospitals.length,
              itemBuilder: (context, index) {
                final hospital = filteredHospitals[index];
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
