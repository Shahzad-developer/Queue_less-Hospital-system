import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:queueless_mobile/core/utils/distance_calculator.dart';
import 'package:queueless_mobile/models/hospital.dart';

void main() {
  group('Hospital Strict Filtering Tests', () {
    test('Accepts genuine hospital amenity', () {
      final tags = {'name': 'General Hospital', 'amenity': 'hospital'};
      expect(Hospital.isGenuineHospital(tags), isTrue);
    });

    test('Accepts genuine healthcare=hospital tag', () {
      final tags = {'name': 'City Memorial Hospital', 'healthcare': 'hospital'};
      expect(Hospital.isGenuineHospital(tags), isTrue);
    });

    test('Strictly excludes pharmacy', () {
      final tags = {'name': 'Walgreens Pharmacy', 'amenity': 'pharmacy'};
      expect(Hospital.isGenuineHospital(tags), isFalse);
    });

    test('Strictly excludes dental clinic', () {
      final tags = {'name': 'Smile Dental Care', 'amenity': 'clinic', 'healthcare': 'clinic'};
      expect(Hospital.isGenuineHospital(tags), isFalse);
    });

    test('Strictly excludes diagnostic laboratories', () {
      final tags = {'name': 'Metro Pathology Lab', 'healthcare': 'laboratory'};
      expect(Hospital.isGenuineHospital(tags), isFalse);
    });

    test('Strictly excludes doctors private offices', () {
      final tags = {'name': 'Dr. Watson Office', 'amenity': 'doctors'};
      expect(Hospital.isGenuineHospital(tags), isFalse);
    });

    test('Strictly excludes chemist/medical stores even if tagged amenity=hospital by mistake', () {
      final tags = {'name': 'Express Chemist & Medical Store', 'amenity': 'hospital'};
      expect(Hospital.isGenuineHospital(tags), isFalse);
    });

    test('Strictly excludes unnamed hospital records', () {
      final element = {
        'type': 'node',
        'id': 1001,
        'lat': 40.7128,
        'lon': -74.0060,
        'tags': {'amenity': 'hospital'}, // No name
      };
      final parsed = Hospital.fromOverpassJson(
        element: element,
        userLat: 40.7128,
        userLon: -74.0060,
        fetchTime: DateTime.now(),
      );
      expect(parsed, isNull);
    });
  });

  group('Geodesic Distance Calculation Tests', () {
    test('Calculates distance between NYU Hospital and Times Square (~4 km)', () {
      final double dist = DistanceCalculator.calculateDistanceKm(
        startLatitude: 40.7397,
        startLongitude: -73.9772,
        endLatitude: 40.7580,
        endLongitude: -73.9855,
      );
      expect(dist, greaterThan(2.0));
      expect(dist, lessThan(6.0));
    });

    test('Calculates 0 distance for identical coordinates', () {
      final double dist = DistanceCalculator.calculateDistanceKm(
        startLatitude: 51.5074,
        startLongitude: -0.1278,
        endLatitude: 51.5074,
        endLongitude: -0.1278,
      );
      expect(dist, equals(0.0));
    });
  });

  group('Overpass JSON Parsing Tests', () {
    test('Correctly parses node element with coordinates', () {
      final element = {
        'type': 'node',
        'id': 12345,
        'lat': 40.7400,
        'lon': -73.9770,
        'tags': {
          'name': 'Bellevue Hospital',
          'amenity': 'hospital',
          'phone': '+1-212-562-4141',
          'addr:street': 'First Avenue',
        },
      };
      final hospital = Hospital.fromOverpassJson(
        element: element,
        userLat: 40.7397,
        userLon: -73.9772,
        fetchTime: DateTime.now(),
      );
      expect(hospital, isNotNull);
      expect(hospital!.name, equals('Bellevue Hospital'));
      expect(hospital.phone, equals('+1-212-562-4141'));
      expect(hospital.latitude, equals(40.7400));
      expect(hospital.longitude, equals(-73.9770));
    });

    test('Correctly parses way element with center coordinates', () {
      final element = {
        'type': 'way',
        'id': 67890,
        'center': {'lat': 40.7410, 'lon': -73.9760},
        'tags': {
          'name': 'NYU Langone Health',
          'amenity': 'hospital',
          'addr:city': 'New York',
        },
      };
      final hospital = Hospital.fromOverpassJson(
        element: element,
        userLat: 40.7397,
        userLon: -73.9772,
        fetchTime: DateTime.now(),
      );
      expect(hospital, isNotNull);
      expect(hospital!.name, equals('NYU Langone Health'));
      expect(hospital.latitude, equals(40.7410));
      expect(hospital.longitude, equals(-73.9760));
    });
  });
}
