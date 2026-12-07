import React, { useState, useEffect } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { MapPin, CheckCircle2, Clock, ShieldAlert, Navigation, PlusCircle, RefreshCw } from 'lucide-react';
import { AdminCard } from '../components/AdminCard';
import { adminApi } from '../services/adminApi';
import { fetchNearbyRealHospitals, OsmHospital } from '../services/overpassDiscovery';

export const HospitalMapPage: React.FC = () => {
  const queryClient = useQueryClient();
  const [filterType, setFilterType] = useState<'all' | 'verified' | 'pending'>('all');
  const [coords, setCoords] = useState<{ lat: number; lon: number } | null>(null);
  const [locationLabel, setLocationLabel] = useState<string>('Detecting your location...');
  const [radiusMeters, setRadiusMeters] = useState<number>(10000);
  const [nearbyOsm, setNearbyOsm] = useState<OsmHospital[]>([]);
  const [osmLoading, setOsmLoading] = useState<boolean>(false);
  const [osmError, setOsmError] = useState<string | null>(null);
  const [registerMessage, setRegisterMessage] = useState<string | null>(null);

  const { data: hospitals = [], isLoading } = useQuery({
    queryKey: ['admin-hospitals'],
    queryFn: () => adminApi.getHospitals(),
  });

  const loadOsmHospitals = async (lat: number, lon: number, radius: number) => {
    setOsmLoading(true);
    setOsmError(null);
    try {
      const list = await fetchNearbyRealHospitals(lat, lon, radius);
      setNearbyOsm(list);
    } catch (err) {
      setOsmError((err as Error).message || 'Failed to fetch nearby hospitals from OpenStreetMap');
    } finally {
      setOsmLoading(false);
    }
  };

  const detectLocationAndFetch = () => {
    if (!navigator.geolocation) {
      setLocationLabel('Geolocation unavailable — using fallback coordinates');
      const fallback = { lat: 33.6844, lon: 73.0479 };
      setCoords(fallback);
      loadOsmHospitals(fallback.lat, fallback.lon, radiusMeters);
      return;
    }

    setLocationLabel('Requesting browser GPS location...');
    navigator.geolocation.getCurrentPosition(
      (pos) => {
        const next = { lat: pos.coords.latitude, lon: pos.coords.longitude };
        setCoords(next);
        setLocationLabel(`GPS: ${next.lat.toFixed(4)}, ${next.lon.toFixed(4)}`);
        loadOsmHospitals(next.lat, next.lon, radiusMeters);
      },
      () => {
        setLocationLabel('GPS permission denied — using default city coordinates');
        const fallback = { lat: 33.6844, lon: 73.0479 };
        setCoords(fallback);
        loadOsmHospitals(fallback.lat, fallback.lon, radiusMeters);
      },
      { enableHighAccuracy: true, timeout: 10000 }
    );
  };

  useEffect(() => {
    detectLocationAndFetch();
  }, []);

  const registerMutation = useMutation({
    mutationFn: (h: OsmHospital) =>
      adminApi.registerHospitalFromDiscovery({
        name: h.name,
        address: h.address,
        city: h.city,
        country: h.country,
        latitude: h.latitude,
        longitude: h.longitude,
        phone: h.phone,
        website: h.website,
      }),
    onSuccess: (_, h) => {
      setRegisterMessage(`"${h.name}" registered in QueueLess with PENDING KYC status. Review it in Verification Requests.`);
      queryClient.invalidateQueries({ queryKey: ['admin-hospitals'] });
      queryClient.invalidateQueries({ queryKey: ['admin-verification-requests'] });
      queryClient.invalidateQueries({ queryKey: ['platform-overview-stats'] });
    },
    onError: (err) => {
      setOsmError((err as Error).message);
    },
  });

  const filtered = hospitals.filter((h) => {
    if (filterType === 'verified') return h.verification_status === 'verified';
    if (filterType === 'pending') return h.verification_status === 'pending' || h.verification_status === 'under_review';
    return true;
  });

  const registeredNames = new Set(hospitals.map((h) => h.name.trim().toLowerCase()));

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-100">Hospital Geographic Discovery & Map</h1>
          <p className="text-sm text-slate-400 mt-1">
            Automatically fetches real hospitals near your location via OpenStreetMap while keeping External Discovery separate from Verified QueueLess Partners.
          </p>
        </div>

        <div className="flex items-center space-x-2">
          {(['all', 'verified', 'pending'] as const).map((mode) => (
            <button
              key={mode}
              type="button"
              onClick={() => setFilterType(mode)}
              className={`px-3 py-1.5 rounded-lg text-xs font-semibold border capitalize ${
                filterType === mode
                  ? 'bg-sky-600 text-white border-sky-500'
                  : 'bg-slate-900 text-slate-400 border-slate-800'
              }`}
            >
              {mode}
            </button>
          ))}
        </div>
      </div>

      {/* Category Separation Banner */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <AdminCard>
          <div className="flex items-center space-x-2 text-emerald-400 text-xs font-semibold mb-1">
            <CheckCircle2 className="h-4 w-4" />
            <span>Verified QueueLess Hospitals</span>
          </div>
          <p className="text-xl font-bold text-slate-100">
            {hospitals.filter((h) => h.verification_status === 'verified').length}
          </p>
          <p className="text-[11px] text-slate-500 mt-1">KYC-approved & eligible for live queues</p>
        </AdminCard>

        <AdminCard>
          <div className="flex items-center space-x-2 text-amber-400 text-xs font-semibold mb-1">
            <Clock className="h-4 w-4" />
            <span>Registered (Pending KYC)</span>
          </div>
          <p className="text-xl font-bold text-slate-100">
            {hospitals.filter((h) => h.verification_status !== 'verified').length}
          </p>
          <p className="text-[11px] text-slate-500 mt-1">Database organizations awaiting verification</p>
        </AdminCard>

        <AdminCard>
          <div className="flex items-center space-x-2 text-sky-400 text-xs font-semibold mb-1">
            <ShieldAlert className="h-4 w-4" />
            <span>External OSM Discovery (Live)</span>
          </div>
          <p className="text-xl font-bold text-slate-100">{nearbyOsm.length} Nearby</p>
          <p className="text-[11px] text-slate-500 mt-1">{locationLabel}</p>
        </AdminCard>
      </div>

      {registerMessage && (
        <div className="p-3.5 rounded-xl bg-emerald-950/60 border border-emerald-800 text-emerald-300 text-xs">
          {registerMessage}
        </div>
      )}

      {/* Live External OpenStreetMap Real Hospitals */}
      <AdminCard title="Live Real Hospitals Near Your Location (OpenStreetMap Overpass)">
        <div className="flex flex-wrap items-center justify-between gap-3 mb-4">
          <div className="flex items-center space-x-2 text-xs text-slate-400">
            <Navigation className="h-4 w-4 text-sky-400" />
            <span>{locationLabel}</span>
          </div>
          <div className="flex items-center space-x-2">
            <select
              value={radiusMeters}
              onChange={(e) => {
                const r = Number(e.target.value);
                setRadiusMeters(r);
                if (coords) loadOsmHospitals(coords.lat, coords.lon, r);
              }}
              className="px-2.5 py-1.5 bg-slate-950 border border-slate-800 rounded-lg text-xs text-slate-200"
            >
              <option value={5000}>5 km radius</option>
              <option value={10000}>10 km radius</option>
              <option value={25000}>25 km radius</option>
              <option value={50000}>50 km radius</option>
            </select>
            <button
              type="button"
              onClick={detectLocationAndFetch}
              className="px-3 py-1.5 rounded-lg bg-slate-800 hover:bg-slate-700 text-xs text-sky-400 font-semibold inline-flex items-center"
            >
              <RefreshCw className="h-3.5 w-3.5 mr-1.5" /> Refresh GPS
            </button>
          </div>
        </div>

        {osmError && (
          <div className="mb-3 p-3 rounded-lg bg-red-950/60 border border-red-800 text-xs text-red-300">
            {osmError}
          </div>
        )}

        {osmLoading ? (
          <p className="text-xs text-slate-400 py-8 text-center">Fetching real hospitals from OpenStreetMap...</p>
        ) : nearbyOsm.length === 0 ? (
          <p className="text-xs text-slate-500 py-8 text-center">No genuine hospitals found within {radiusMeters / 1000} km.</p>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-3">
            {nearbyOsm.map((h) => {
              const alreadyRegistered = registeredNames.has(h.name.toLowerCase());
              return (
                <div key={h.osmId} className="p-3.5 rounded-xl bg-slate-950 border border-slate-800 text-xs flex flex-col justify-between">
                  <div>
                    <div className="flex items-center justify-between gap-2 mb-1">
                      <span className="font-semibold text-slate-100 truncate">{h.name}</span>
                      <span className="text-[11px] font-mono text-sky-400 whitespace-nowrap">
                        {h.distanceKm.toFixed(1)} km
                      </span>
                    </div>
                    <p className="text-slate-400 line-clamp-2">{h.address}</p>
                    <p className="text-[10px] text-slate-500 mt-1.5 font-mono">
                      OSM {h.osmId} · {h.latitude.toFixed(4)}, {h.longitude.toFixed(4)}
                    </p>
                  </div>
                  <div className="mt-3 pt-2.5 border-t border-slate-800 flex items-center justify-between">
                    <span className="text-[10px] uppercase font-semibold text-slate-500">External Discovery</span>
                    {alreadyRegistered ? (
                      <span className="text-[11px] font-semibold text-emerald-400">Already Registered</span>
                    ) : (
                      <button
                        type="button"
                        disabled={registerMutation.isPending}
                        onClick={() => registerMutation.mutate(h)}
                        className="inline-flex items-center px-2.5 py-1 rounded bg-sky-600 hover:bg-sky-500 text-white font-semibold text-[11px]"
                      >
                        <PlusCircle className="h-3 w-3 mr-1" /> Onboard (Pending KYC)
                      </button>
                    )}
                  </div>
                </div>
              );
            })}
          </div>
        )}
      </AdminCard>

      <AdminCard title="Registered QueueLess Hospital Coordinates">
        {isLoading ? (
          <p className="text-xs text-slate-400 py-8 text-center">Loading geographic records...</p>
        ) : filtered.length === 0 ? (
          <p className="text-xs text-slate-500 py-8 text-center">No registered hospitals in this filter.</p>
        ) : (
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-3">
            {filtered.map((h) => (
              <div key={h.id} className="p-3.5 rounded-xl bg-slate-950 border border-slate-800 text-xs">
                <div className="flex items-center justify-between mb-1">
                  <span className="font-semibold text-slate-100 truncate">{h.name}</span>
                  <span
                    className={`px-2 py-0.5 rounded text-[10px] font-bold uppercase ${
                      h.verification_status === 'verified'
                        ? 'bg-emerald-950 text-emerald-300'
                        : 'bg-amber-950 text-amber-300'
                    }`}
                  >
                    {h.verification_status}
                  </span>
                </div>
                <p className="text-slate-400 flex items-center mt-1">
                  <MapPin className="h-3.5 w-3.5 mr-1 text-sky-400" />
                  {[h.city, h.country].filter(Boolean).join(', ') || h.address}
                </p>
                <p className="text-[11px] text-slate-500 mt-2 font-mono">
                  Lat: {Number(h.latitude).toFixed(5)} · Lng: {Number(h.longitude).toFixed(5)}
                </p>
              </div>
            ))}
          </div>
        )}
      </AdminCard>
    </div>
  );
};
