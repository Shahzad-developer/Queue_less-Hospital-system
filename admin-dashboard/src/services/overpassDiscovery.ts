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
  'https://overpass.private.coffee/api/interpreter',
  'https://overpass.kumi.systems/api/interpreter',
  'https://maps.mail.ru/osm/tools/overpass/api/interpreter',
];

export async function fetchNearbyRealHospitals(
  latitude: number,
  longitude: number,
  radiusMeters: number = 10000
): Promise<OsmHospital[]> {
  const query = `
[out:json][timeout:25];
(
  nwr["amenity"="hospital"](around:${radiusMeters},${latitude},${longitude});
  nwr["healthcare"="hospital"](around:${radiusMeters},${latitude},${longitude});
);
out center qt;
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
    // Fallback to OpenStreetMap Nominatim bounding-box search when Overpass mirrors 502/504
    const degDelta = radiusMeters / 111320;
    const minLon = longitude - degDelta;
    const maxLon = longitude + degDelta;
    const minLat = latitude - degDelta;
    const maxLat = latitude + degDelta;
    const nomUrl = `https://nominatim.openstreetmap.org/search?q=hospital&format=jsonv2&addressdetails=1&bounded=1&viewbox=${minLon},${maxLat},${maxLon},${minLat}&limit=30`;

    const nomResp = await fetch(nomUrl, {
      headers: { Accept: 'application/json' },
    });
    if (!nomResp.ok) {
      throw lastError || new Error('All OpenStreetMap mirrors are temporarily unavailable.');
    }
    const nomItems: any[] = await nomResp.json();
    const results: OsmHospital[] = [];
    const seen = new Set<string>();

    for (const item of nomItems) {
      const name = String(item.name || item.display_name?.split(',')[0] || '').trim();
      if (!name) continue;
      const lower = name.toLowerCase();
      if (EXCLUDED_KEYWORDS.some((kw) => lower.includes(kw))) continue;

      const lat = Number(item.lat);
      const lon = Number(item.lon);
      if (Number.isNaN(lat) || Number.isNaN(lon)) continue;

      const dist = calculateHaversineKm(latitude, longitude, lat, lon);
      if (dist * 1000 > radiusMeters) continue;

      const key = `${lower}_${lat.toFixed(3)}_${lon.toFixed(3)}`;
      if (seen.has(key)) continue;
      seen.add(key);

      results.push({
        osmId: `nominatim/${item.osm_id || item.place_id}`,
        name,
        address: item.display_name || 'Address via OpenStreetMap',
        city: item.address?.city || item.address?.town,
        country: item.address?.country,
        latitude: lat,
        longitude: lon,
        distanceKm: dist,
      });
    }
    return results.sort((a, b) => a.distanceKm - b.distanceKm);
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
