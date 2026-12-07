export interface OsmHospital {
  osmId: string;
  name: string;
  address: string;
  city?: string;
  country?: string;
  latitude: number;
  longitude: number;
  phone?: string;
  website?: string;
  distanceKm: number;
}

const EXCLUDED_KEYWORDS = [
  'pharmacy',
  'chemist',
  'medical store',
  'drugstore',
  'clinic',
  'dental',
  'dentist',
  'laboratory',
  'diagnostic',
  'diagnostics',
  'pathology',
  'lab ',
  'private practice',
  'doctor office',
  'veterinary',
  'vet ',
];

function calculateHaversineKm(lat1: number, lon1: number, lat2: number, lon2: number): number {
  const R = 6371;
  const dLat = ((lat2 - lat1) * Math.PI) / 180;
  const dLon = ((lon2 - lon1) * Math.PI) / 180;
  const a =
    Math.sin(dLat / 2) * Math.sin(dLat / 2) +
    Math.cos((lat1 * Math.PI) / 180) *
      Math.cos((lat2 * Math.PI) / 180) *
      Math.sin(dLon / 2) *
      Math.sin(dLon / 2);
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

function isGenuineHospital(tags: Record<string, string>): boolean {
  const amenity = (tags.amenity || '').toLowerCase();
  const healthcare = (tags.healthcare || '').toLowerCase();
  const name = (tags.name || '').toLowerCase();

  if (!name.trim()) return false;
  if (amenity !== 'hospital' && healthcare !== 'hospital') return false;
  if (['clinic', 'pharmacy', 'doctors', 'dentist', 'laboratory'].includes(amenity)) return false;
  if (['clinic', 'pharmacy', 'doctor', 'dentist', 'laboratory', 'blood_donation'].includes(healthcare)) return false;

  for (const kw of EXCLUDED_KEYWORDS) {
    if (name.includes(kw)) return false;
  }
  return true;
}

const OVERPASS_MIRRORS = [
  'https://overpass-api.de/api/interpreter',
  'https://overpass.kumi.systems/api/interpreter',
  'https://maps.mail.ru/osm/tools/overpass/api/interpreter',
];

export async function fetchNearbyRealHospitals(
  latitude: number,
  longitude: number,
  radiusMeters: number = 10000
): Promise<OsmHospital[]> {
  const query = `
[out:json][timeout:15];
(
  node["amenity"="hospital"](around:${radiusMeters},${latitude},${longitude});
  way["amenity"="hospital"](around:${radiusMeters},${latitude},${longitude});
  relation["amenity"="hospital"](around:${radiusMeters},${latitude},${longitude});
  node["healthcare"="hospital"](around:${radiusMeters},${latitude},${longitude});
  way["healthcare"="hospital"](around:${radiusMeters},${latitude},${longitude});
);
out center tags;
`;

  let json: any = null;
  let lastError: Error | null = null;

  for (const endpoint of OVERPASS_MIRRORS) {
    try {
      const response = await fetch(endpoint, {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: `data=${encodeURIComponent(query)}`,
      });
      if (!response.ok) {
        lastError = new Error(`Overpass mirror ${endpoint} returned ${response.status}`);
        continue;
      }
      json = await response.json();
      break;
    } catch (err) {
      lastError = err as Error;
    }
  }

  if (!json) {
    throw lastError || new Error('All OpenStreetMap Overpass mirrors are temporarily unavailable.');
  }
  const elements: any[] = json.elements || [];
  const seen = new Set<string>();
  const results: OsmHospital[] = [];

  for (const el of elements) {
    const tags: Record<string, string> = el.tags || {};
    if (!isGenuineHospital(tags)) continue;

    const lat = el.lat ?? el.center?.lat;
    const lon = el.lon ?? el.center?.lon;
    if (typeof lat !== 'number' || typeof lon !== 'number') continue;

    const dedupeKey = `${tags.name.trim().toLowerCase()}_${lat.toFixed(3)}_${lon.toFixed(3)}`;
    if (seen.has(dedupeKey)) continue;
    seen.add(dedupeKey);

    const addrParts = [tags['addr:street'], tags['addr:housenumber'], tags['addr:suburb'], tags['addr:city']].filter(Boolean);

    results.push({
      osmId: `${el.type}/${el.id}`,
      name: tags.name.trim(),
      address: addrParts.join(', ') || tags['addr:full'] || 'Address via OpenStreetMap',
      city: tags['addr:city'] || tags['addr:town'],
      country: tags['addr:country'],
      latitude: lat,
      longitude: lon,
      phone: tags.phone || tags['contact:phone'],
      website: tags.website || tags['contact:website'],
      distanceKm: calculateHaversineKm(latitude, longitude, lat, lon),
    });
  }

  return results.sort((a, b) => a.distanceKm - b.distanceKm);
}
