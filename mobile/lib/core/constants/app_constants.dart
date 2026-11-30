class AppConstants {
  static const String appName = 'QueueLess';
  static const String appTagline = 'Skip the waiting room. Join virtual queues at genuine hospitals.';
  
  // Overpass OpenStreetMap endpoint
  static const String overpassUrl = 'https://overpass-api.de/api/interpreter';
  
  // Default radius options in meters
  static const int defaultRadiusMeters = 10000; // 10 km
  static const List<int> radiusOptionsMeters = [5000, 10000, 25000, 50000];
  
  // Cache TTL
  static const Duration hospitalCacheTtl = Duration(minutes: 30);
}
