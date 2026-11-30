class AppConfig {
  static const String appName = 'QueueLess';
  static const String appVersion = '1.0.0';
  
  // Supabase Configuration
  // Fallbacks for local emulator / development
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'http://localhost:54321',
  );
  
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'anon-key-placeholder',
  );

  // OpenStreetMap Overpass API
  static const String defaultOverpassEndpoint = 'https://overpass-api.de/api/interpreter';
  
  // Search Radii Options (in meters)
  static const int radius5km = 5000;
  static const int radius10km = 10000;
  static const int radius25km = 25000;
  static const int radius50km = 50000;
  static const int defaultRadiusMeters = radius10km;

  // Timeout settings
  static const Duration apiTimeout = Duration(seconds: 15);
  static const Duration cacheTtl = Duration(minutes: 30);
}
