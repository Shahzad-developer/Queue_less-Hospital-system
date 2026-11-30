import '../core/config/app_config.dart';
import '../models/hospital.dart';
import '../services/overpass_service.dart';
import '../services/supabase_service.dart';

class HospitalRepository {
  final OverpassService _overpassService;
  final SupabaseService _supabaseService;

  HospitalRepository({
    OverpassService? overpassService,
    SupabaseService? supabaseService,
  })  : _overpassService = overpassService ?? OverpassService(),
        _supabaseService = supabaseService ?? SupabaseService();

  /// Queries real hospitals from Overpass API and merges with verified QueueLess partners
  Future<List<Hospital>> getHospitals({
    required double latitude,
    required double longitude,
    int radiusMeters = AppConfig.defaultRadiusMeters,
    bool forceRefresh = false,
  }) async {
    // 1. Fetch real hospitals from OpenStreetMap Overpass API
    final List<Hospital> osmHospitals = await _overpassService.fetchNearbyHospitals(
      latitude: latitude,
      longitude: longitude,
      radiusMeters: radiusMeters,
      forceRefresh: forceRefresh,
    );

    // 2. Fetch verified QueueLess partner businesses
    final List<Hospital> verifiedHospitals = await _supabaseService.fetchVerifiedHospitals(
      userLat: latitude,
      userLon: longitude,
    );

    // 3. Merge: If an OSM hospital matches a verified QueueLess business by name or proximity, link them
    final Map<String, Hospital> mergedMap = {};

    for (final hospital in osmHospitals) {
      mergedMap[hospital.id] = hospital;
    }

    for (final verified in verifiedHospitals) {
      // Find matching OSM hospital within 500 meters or matching name
      bool matched = false;
      for (final key in mergedMap.keys) {
        final existing = mergedMap[key]!;
        if (existing.name.toLowerCase() == verified.name.toLowerCase() ||
            (existing.latitude - verified.latitude).abs() < 0.005 &&
                (existing.longitude - verified.longitude).abs() < 0.005) {
          mergedMap[key] = existing.copyWith(
            isQueueLessRegistered: true,
            queueLessBusinessId: verified.queueLessBusinessId,
          );
          matched = true;
          break;
        }
      }

      // If not in OSM results (e.g. further or newly constructed), add directly
      if (!matched) {
        mergedMap[verified.id] = verified;
      }
    }

    final List<Hospital> result = mergedMap.values.toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

    return result;
  }
}
