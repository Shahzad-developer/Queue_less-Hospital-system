import React, { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { MapPin, CheckCircle2, Clock, ShieldAlert } from 'lucide-react';
import { AdminCard } from '../components/AdminCard';
import { adminApi } from '../services/adminApi';

export const HospitalMapPage: React.FC = () => {
  const [filterType, setFilterType] = useState<'all' | 'verified' | 'pending'>('all');

  const { data: hospitals = [], isLoading } = useQuery({
    queryKey: ['admin-hospitals'],
    queryFn: () => adminApi.getHospitals(),
  });

  const filtered = hospitals.filter((h) => {
    if (filterType === 'verified') return h.verification_status === 'verified';
    if (filterType === 'pending') return h.verification_status === 'pending' || h.verification_status === 'under_review';
    return true;
  });

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-100">Hospital Geographic Distribution</h1>
          <p className="text-sm text-slate-400 mt-1">
            Registered QueueLess organizations & verified partner coordinates. External OpenStreetMap discovery records remain strictly separate.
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
            <span>External OSM Discovery</span>
          </div>
          <p className="text-xl font-bold text-slate-100">Separated</p>
          <p className="text-[11px] text-slate-500 mt-1">Never auto-merged or marked verified</p>
        </AdminCard>
      </div>

      <AdminCard title="Registered Hospital Coordinates">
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
