import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/config/app_config.dart';
import '../models/hospital.dart';
import '../repositories/hospital_repository.dart';
import 'location_provider.dart';

final hospitalRepositoryProvider = Provider<HospitalRepository>((ref) {
  return HospitalRepository();
});

// Radius filter provider (5km, 10km, 25km, 50km)
final searchRadiusProvider = StateProvider<int>((ref) => AppConfig.defaultRadiusMeters);

// Search query filter provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// Hospital list provider reacting to location and radius
final hospitalListProvider = FutureProvider<List<Hospital>>((ref) async {
  final locationAsync = ref.watch(locationProvider);
  final radius = ref.watch(searchRadiusProvider);
  final repo = ref.watch(hospitalRepositoryProvider);

  final location = locationAsync.value ?? LocationService.fallbackLocation;

  return await repo.getHospitals(
    latitude: location.latitude,
    longitude: location.longitude,
    radiusMeters: radius,
  );
});

// Filtered hospital provider (by search term)
final filteredHospitalsProvider = Provider<List<Hospital>>((ref) {
  final hospitalsAsync = ref.watch(hospitalListProvider);
  final query = ref.watch(searchQueryProvider).toLowerCase().trim();

  final hospitals = hospitalsAsync.value ?? [];
  if (query.isEmpty) return hospitals;

  return hospitals.where((h) => h.name.toLowerCase().contains(query)).toList();
});
