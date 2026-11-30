import 'dart:math';

class Hospital {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double distanceKm;
  final String? address;
  final String? city;
  final String? phone;
  final String? website;
  final String? openingHours;
  final String dataSource; // 'openstreetmap' or 'queueless_verified'
  final DateTime lastFetched;
  final bool isQueueLessRegistered;
  final String? queueLessBusinessId;

  const Hospital({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
    this.address,
    this.city,
    this.phone,
    this.website,
    this.openingHours,
    this.dataSource = 'OpenStreetMap (Overpass API)',
    required this.lastFetched,
    this.isQueueLessRegistered = false,
    this.queueLessBusinessId,
  });

  /// Strict filtering for Overpass elements:
  /// ONLY accept records that represent actual hospitals.
  /// Strictly EXCLUDES: pharmacies, clinics, laboratories, doctor offices, dentists, medical stores.
  static bool isGenuineHospital(Map<String, dynamic> tags) {
    final String? amenity = tags['amenity']?.toString().toLowerCase().trim();
    final String? healthcare = tags['healthcare']?.toString().toLowerCase().trim();
    final String? shop = tags['shop']?.toString().toLowerCase().trim();
    final String? dispensing = tags['dispensing']?.toString().toLowerCase().trim();

    // 1. Strict Exclusions
    const List<String> excludedKeywords = [
      'pharmacy',
      'clinic',
      'laboratory',
      'lab',
      'doctors',
      'doctor',
      'dentist',
      'physiotherapist',
      'alternative',
      'optician',
      'chemist',
      'medical_supply',
      'blood_donation',
      'sample_collection',
    ];

    if (amenity != null && excludedKeywords.contains(amenity)) return false;
    if (healthcare != null && excludedKeywords.contains(healthcare)) return false;
    if (shop != null) return false; // Any shop/store is excluded
    if (dispensing == 'yes') return false; // Medical dispensary

    // Name-based safety check against clinics or pharmacies masquerading under hospital tag
    final String name = (tags['name'] ?? tags['name:en'] ?? '').toString().toLowerCase();
    if (name.contains('pharmacy') ||
        name.contains('chemist') ||
        name.contains('medical store') ||
        name.contains('dental clinic') ||
        name.contains('eye clinic') ||
        name.contains('diagnostic center') ||
        name.contains('pathology lab')) {
      return false;
    }

    // 2. Strict Inclusions
    final bool isHospitalAmenity = amenity == 'hospital';
    final bool isHospitalHealthcare = healthcare == 'hospital';

    return isHospitalAmenity || isHospitalHealthcare;
  }

  /// Parses an OpenStreetMap Overpass JSON element (node or way)
  static Hospital? fromOverpassJson({
    required Map<String, dynamic> element,
    required double userLat,
    required double userLon,
    required DateTime fetchTime,
  }) {
    final Map<String, dynamic>? tags = element['tags'] != null
        ? Map<String, dynamic>.from(element['tags'])
        : null;

    if (tags == null) return null;

    // Apply strict hospital filtering
    if (!isGenuineHospital(tags)) return null;

    // Normalize hospital name
    String? name = tags['name'] ?? tags['name:en'] ?? tags['official_name'];
    if (name == null || name.trim().isEmpty) {
      return null; // Exclude anonymous hospital nodes without names
    }
    name = name.trim();

    // Extract coordinates: Overpass ways return 'center' {lat, lon}; nodes return 'lat', 'lon'
    double? lat;
    double? lon;

    if (element['type'] == 'node') {
      lat = (element['lat'] as num?)?.toDouble();
      lon = (element['lon'] as num?)?.toDouble();
    } else if (element['center'] != null) {
      lat = (element['center']['lat'] as num?)?.toDouble();
      lon = (element['center']['lon'] as num?)?.toDouble();
    }

    if (lat == null || lon == null) return null;

    // Extract address tags
    final List<String> addressParts = [];
    if (tags['addr:housenumber'] != null) addressParts.add(tags['addr:housenumber']);
    if (tags['addr:street'] != null) addressParts.add(tags['addr:street']);
    if (tags['addr:suburb'] != null) addressParts.add(tags['addr:suburb']);
    if (tags['addr:city'] != null) addressParts.add(tags['addr:city']);
    final String? address = addressParts.isNotEmpty ? addressParts.join(', ') : tags['address'];

    // Calculate distance
    const double earthRadiusKm = 6371.0;
    final double dLat = (lat - userLat) * (pi / 180.0);
    final double dLon = (lon - userLon) * (pi / 180.0);
    final double a = sin(dLat / 2) * sin(dLat / 2) +
        sin(dLon / 2) * sin(dLon / 2) * cos(userLat * (pi / 180.0)) * cos(lat * (pi / 180.0));
    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    final double dist = earthRadiusKm * c;

    final String osmId = '${element['type']}/${element['id']}';

    return Hospital(
      id: osmId,
      name: name,
      latitude: lat,
      longitude: lon,
      distanceKm: dist,
      address: address,
      city: tags['addr:city'],
      phone: tags['phone'] ?? tags['contact:phone'],
      website: tags['website'] ?? tags['contact:website'],
      openingHours: tags['opening_hours'],
      dataSource: 'OpenStreetMap Overpass',
      lastFetched: fetchTime,
      isQueueLessRegistered: false,
    );
  }

  /// Factory for registered QueueLess business retrieved from Supabase
  factory Hospital.fromSupabaseBusiness({
    required Map<String, dynamic> row,
    required double userLat,
    required double userLon,
  }) {
    final double lat = (row['latitude'] as num).toDouble();
    final double lon = (row['longitude'] as num).toDouble();

    const double earthRadiusKm = 6371.0;
    final double dLat = (lat - userLat) * (pi / 180.0);
    final double dLon = (lon - userLon) * (pi / 180.0);
    final double a = sin(dLat / 2) * sin(dLat / 2) +
        sin(dLon / 2) * sin(dLon / 2) * cos(userLat * (pi / 180.0)) * cos(lat * (pi / 180.0));
    final double dist = earthRadiusKm * 2 * atan2(sqrt(a), sqrt(1 - a));

    return Hospital(
      id: row['id'],
      name: row['name'],
      latitude: lat,
      longitude: lon,
      distanceKm: dist,
      address: row['address'],
      city: row['city'],
      phone: row['phone'],
      website: row['website'],
      dataSource: 'QueueLess Verified Partner',
      lastFetched: DateTime.now(),
      isQueueLessRegistered: true,
      queueLessBusinessId: row['id'],
    );
  }

  Hospital copyWith({
    bool? isQueueLessRegistered,
    String? queueLessBusinessId,
  }) {
    return Hospital(
      id: id,
      name: name,
      latitude: latitude,
      longitude: longitude,
      distanceKm: distanceKm,
      address: address,
      city: city,
      phone: phone,
      website: website,
      openingHours: openingHours,
      dataSource: dataSource,
      lastFetched: lastFetched,
      isQueueLessRegistered: isQueueLessRegistered ?? this.isQueueLessRegistered,
      queueLessBusinessId: queueLessBusinessId ?? this.queueLessBusinessId,
    );
  }
}
