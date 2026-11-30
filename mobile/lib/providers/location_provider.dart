import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/location_service.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

class LocationNotifier extends StateNotifier<AsyncValue<LocationResult>> {
  final LocationService _locationService;

  LocationNotifier(this._locationService)
      : super(const AsyncValue.data(LocationService.fallbackLocation)) {
    detectLocation();
  }

  Future<void> detectLocation() async {
    state = const AsyncValue.loading();
    try {
      final loc = await _locationService.getCurrentLocation();
      state = AsyncValue.data(loc);
    } catch (e) {
      // Fallback gracefully on simulator / permission denied
      state = const AsyncValue.data(LocationService.fallbackLocation);
    }
  }

  void setManualLocation(LocationResult location) {
    state = AsyncValue.data(location);
  }
}

final locationProvider = StateNotifierProvider<LocationNotifier, AsyncValue<LocationResult>>((ref) {
  final service = ref.watch(locationServiceProvider);
  return LocationNotifier(service);
});
