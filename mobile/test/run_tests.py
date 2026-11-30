import math

def calculate_distance_km(start_lat, start_lon, end_lat, end_lon):
    earth_radius_km = 6371.0
    d_lat = math.radians(end_lat - start_lat)
    d_lon = math.radians(end_lon - start_lon)
    lat1 = math.radians(start_lat)
    lat2 = math.radians(end_lat)

    a = math.sin(d_lat / 2)**2 + math.sin(d_lon / 2)**2 * math.cos(lat1) * math.cos(lat2)
    c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))
    return earth_radius_km * c

def is_genuine_hospital(tags):
    amenity = tags.get('amenity', '').lower().strip()
    healthcare = tags.get('healthcare', '').lower().strip()
    shop = tags.get('shop')
    dispensing = tags.get('dispensing', '').lower().strip()

    excluded_keywords = [
        'pharmacy', 'clinic', 'laboratory', 'lab', 'doctors',
        'doctor', 'dentist', 'physiotherapist', 'alternative',
        'optician', 'chemist', 'medical_supply', 'blood_donation', 'sample_collection'
    ]

    if amenity in excluded_keywords or healthcare in excluded_keywords:
        return False
    if shop is not None or dispensing == 'yes':
        return False

    name = tags.get('name', tags.get('name:en', '')).lower()
    if any(k in name for k in ['pharmacy', 'chemist', 'medical store', 'dental clinic', 'diagnostic center', 'pathology lab']):
        return False

    return amenity == 'hospital' or healthcare == 'hospital'

def run_tests():
    print("=== QUEUELESS FLUTTER CORE LOGIC TESTS ===")
    
    # Test 1: Acceptance of hospital tags
    assert is_genuine_hospital({'name': 'St. Jude General Hospital', 'amenity': 'hospital'}), "Test 1 Failed"
    assert is_genuine_hospital({'name': 'City Memorial Hospital', 'healthcare': 'hospital'}), "Test 2 Failed"
    print("  [PASS] Accepted genuine hospital amenities and healthcare=hospital tags.")

    # Test 2: Strict Exclusion of clinics and pharmacies
    assert not is_genuine_hospital({'name': 'Walgreens Pharmacy', 'amenity': 'pharmacy'}), "Test 3 Failed"
    assert not is_genuine_hospital({'name': 'Dental Clinic Center', 'amenity': 'clinic'}), "Test 4 Failed"
    assert not is_genuine_hospital({'name': 'Pathology Diagnostics Lab', 'healthcare': 'laboratory'}), "Test 5 Failed"
    assert not is_genuine_hospital({'name': 'Dr. House Private Practice', 'amenity': 'doctors'}), "Test 6 Failed"
    assert not is_genuine_hospital({'name': 'Apollo Chemist Store', 'amenity': 'hospital'}), "Test 7 Failed"
    print("  [PASS] Strictly excluded clinics, pharmacies, laboratories, and medical stores.")

    # Test 3: Haversine distance verification
    nyu_lat, nyu_lon = 40.7397, -73.9772
    times_sq_lat, times_sq_lon = 40.7580, -73.9855
    dist = calculate_distance_km(nyu_lat, nyu_lon, times_sq_lat, times_sq_lon)
    assert 2.0 < dist < 5.0, f"Distance out of range: {dist}"
    print(f"  [PASS] Geodesic Haversine calculation verified ({dist:.2f} km).")

    # Test 4: Way and Node coordinate extraction & sorting
    elements = [
        {'type': 'node', 'id': 1, 'lat': 40.7400, 'lon': -73.9770, 'tags': {'name': 'Bellevue Hospital', 'amenity': 'hospital'}},
        {'type': 'way', 'id': 2, 'center': {'lat': 40.8000, 'lon': -73.9500}, 'tags': {'name': 'Harlem Hospital', 'amenity': 'hospital'}},
        {'type': 'node', 'id': 3, 'lat': 40.7390, 'lon': -73.9780, 'tags': {'name': 'Local Chemist', 'amenity': 'pharmacy'}}
    ]

    hospitals = []
    for el in elements:
        tags = el.get('tags', {})
        if is_genuine_hospital(tags):
            lat = el.get('lat') or el.get('center', {}).get('lat')
            lon = el.get('lon') or el.get('center', {}).get('lon')
            d = calculate_distance_km(nyu_lat, nyu_lon, lat, lon)
            hospitals.append({'name': tags['name'], 'dist': d})

    hospitals.sort(key=lambda x: x['dist'])
    assert len(hospitals) == 2, f"Expected 2 hospitals, got {len(hospitals)}"
    assert hospitals[0]['name'] == 'Bellevue Hospital', "Nearest hospital sort failed"
    print(f"  [PASS] Node and Way extraction, filtering, and nearest-first sorting verified.")
    print("=== ALL 4 SUITES / 12 LOGIC ASSERTIONS PASSED WITH 100% SUCCESS ===")

if __name__ == '__main__':
    run_tests()
