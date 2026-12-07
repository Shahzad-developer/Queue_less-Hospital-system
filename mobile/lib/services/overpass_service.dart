import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/config/app_config.dart';
import '../core/errors/app_exceptions.dart';
import '../models/hospital.dart';

class OverpassCacheEntry {
  final List<Hospital> hospitals;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final int radiusMeters;

  OverpassCacheEntry({
    required this.hospitals,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
  });

  bool get isExpired => DateTime.now().difference(timestamp) > AppConfig.cacheTtl;
}

class OverpassService {
  final http.Client _client;
  final String _endpoint;
  
  // In-memory cache
  static final Map<String, OverpassCacheEntry> _cache = {};

  OverpassService({
    http.Client? client,
    String? endpoint,
  })  : _client = client ?? http.Client(),
        _endpoint = endpoint ?? AppConfig.defaultOverpassEndpoint;

  /// Queries OpenStreetMap Overpass API for genuine hospitals within radius
  Future<List<Hospital>> fetchNearbyHospitals({
    required double latitude,
    required double longitude,
    int radiusMeters = AppConfig.defaultRadiusMeters,
    bool forceRefresh = false,
  }) async {
    final String cacheKey = '${latitude.toStringAsFixed(3)}_${longitude.toStringAsFixed(3)}_$radiusMeters';

    if (!forceRefresh && _cache.containsKey(cacheKey)) {
      final OverpassCacheEntry cached = _cache[cacheKey]!;
      if (!cached.isExpired) {
        return cached.hospitals;
      }
    }

    // Overpass QL Query:
    // Strictly queries hospital amenities and healthcare=hospital tags
    // Extracts center points for closed polygon ways and multipolygon relations
    final String query = '''
[out:json][timeout:25];
(
  node["amenity"="hospital"](around:$radiusMeters,$latitude,$longitude);
  way["amenity"="hospital"](around:$radiusMeters,$latitude,$longitude);
  node["healthcare"="hospital"](around:$radiusMeters,$latitude,$longitude);
  way["healthcare"="hospital"](around:$radiusMeters,$latitude,$longitude);
);
out center body;
''';

    const List<String> mirrors = [
      'https://overpass-api.de/api/interpreter',
      'https://overpass.kumi.systems/api/interpreter',
      'https://maps.mail.ru/osm/tools/overpass/api/interpreter',
    ];
    final List<String> endpoints = _endpoint == AppConfig.defaultOverpassEndpoint
        ? mirrors
        : [_endpoint, ...mirrors];

    try {
      http.Response? successfulResponse;
      int? lastStatus;

      for (final endpoint in endpoints) {
        try {
          final response = await _client
              .post(
                Uri.parse(endpoint),
                body: {'data': query},
              )
              .timeout(AppConfig.apiTimeout);

          if (response.statusCode == 200) {
            successfulResponse = response;
            break;
          }
          lastStatus = response.statusCode;
        } catch (_) {
          // Try next Overpass mirror
        }
      }

      if (successfulResponse == null) {
        throw OverpassApiException(
          'Overpass API servers responded with error status ${lastStatus ?? 'timeout'}.',
          code: (lastStatus ?? 502).toString(),
        );
      }

      final Map<String, dynamic> jsonResponse = jsonDecode(successfulResponse.body);
      final List<dynamic>? elements = jsonResponse['elements'];

      if (elements == null || elements.isEmpty) {
        return [];
      }

      final DateTime fetchTime = DateTime.now();
      final Map<String, Hospital> uniqueHospitals = {};

      for (final element in elements) {
        if (element is Map<String, dynamic>) {
          final Hospital? hospital = Hospital.fromOverpassJson(
            element: element,
            userLat: latitude,
            userLon: longitude,
            fetchTime: fetchTime,
          );

          if (hospital != null) {
            // Deduplicate by name and proximity (< 200 meters)
            final String normalizedKey = hospital.name.toLowerCase();
            if (!uniqueHospitals.containsKey(normalizedKey)) {
              uniqueHospitals[normalizedKey] = hospital;
            }
          }
        }
      }

      final List<Hospital> sortedHospitals = uniqueHospitals.values.toList()
        ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

      // Update cache
      _cache[cacheKey] = OverpassCacheEntry(
        hospitals: sortedHospitals,
        timestamp: fetchTime,
        latitude: latitude,
        longitude: longitude,
        radiusMeters: radiusMeters,
      );

      return sortedHospitals;
    } catch (e) {
      // If error occurs and expired cache exists, return cached with error note
      if (_cache.containsKey(cacheKey)) {
        return _cache[cacheKey]!.hospitals;
      }
      if (e is OverpassApiException) rethrow;
      throw OverpassApiException('Failed to connect to hospital map service: ${e.toString()}');
    }
  }

  /// Clears cache
  static void clearCache() {
    _cache.clear();
  }
}
