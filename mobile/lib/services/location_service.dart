import 'package:geolocator/geolocator.dart';
import '../core/errors/app_exceptions.dart';

class LocationResult {
  final double latitude;
  final double longitude;
  final String description;
  final bool isManual;

  const LocationResult({
    required this.latitude,
    required this.longitude,
    required this.description,
    this.isManual = false,
  });
}

class LocationService {
  /// Default fallback location: New York Medical District
  static const LocationResult fallbackLocation = LocationResult(
    latitude: 40.7397,
    longitude: -73.9772,
    description: 'New York Medical District (Default)',
    isManual: true,
  );

  /// Preset manual locations for convenience
  static const List<LocationResult> presetLocations = [
    LocationResult(
      latitude: 40.7397,
      longitude: -73.9772,
      description: 'Manhattan, New York (NYU Medical Area)',
      isManual: true,
    ),
    LocationResult(
      latitude: 51.5033,
      longitude: -0.1195,
      description: 'Central London (St Thomas Hospital Area)',
      isManual: true,
    ),
    LocationResult(
      latitude: 37.7631,
      longitude: -122.4580,
      description: 'San Francisco (UCSF Medical Center Area)',
      isManual: true,
    ),
  ];

  /// Checks if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Checks current permission state
  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  /// Requests runtime GPS permission
  Future<LocationPermission> requestPermission() async {
    return await Geolocator.requestPermission();
  }

  /// Retrieves the current GPS position with timeout and error handling
  Future<LocationResult> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw LocationException('Location services are disabled on your device. Please enable GPS.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw LocationException('Location permission was denied. You can select a location manually.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw LocationException('Location permissions are permanently denied in settings. Please choose a location manually or enable in device settings.');
    }

    try {
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      return LocationResult(
        latitude: position.latitude,
        longitude: position.longitude,
        description: 'Current GPS Location',
        isManual: false,
      );
    } catch (e) {
      // Fallback to last known position if current times out
      final Position? lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        return LocationResult(
          latitude: lastKnown.latitude,
          longitude: lastKnown.longitude,
          description: 'Last Known Position',
          isManual: false,
        );
      }
      throw LocationException('Unable to acquire GPS signal. Try selecting location manually.');
    }
  }
}
