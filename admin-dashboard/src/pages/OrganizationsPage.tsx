import React, { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { Link } from 'react-router-dom';
import { Search, Building, MapPin, ExternalLink } from 'lucide-react';
import { AdminCard } from '../components/AdminCard';
import { adminApi } from '../services/adminApi';

export const OrganizationsPage: React.FC = () => {
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState('all');
  const [activeFilter, setActiveFilter] = useState('all');
  const [cityFilter, setCityFilter] = useState('');

  const { data: hospitals = [], isLoading } = useQuery({
    queryKey: ['admin-hospitals'],
    queryFn: () => adminApi.getHospitals(),
  });

  const filtered = hospitals.filter((h) => {
    const matchesSearch =
      h.name.toLowerCase().includes(search.toLowerCase()) ||
      (h.email || '').toLowerCase().includes(search.toLowerCase());
    const matchesStatus = statusFilter === 'all' || h.verification_status === statusFilter;
    const matchesActive =
      activeFilter === 'all' ||
      (activeFilter === 'active' && h.is_active) ||
      (activeFilter === 'inactive' && !h.is_active);
    const matchesCity =
      !cityFilter ||
      (h.city || '').toLowerCase().includes(cityFilter.toLowerCase()) ||
      (h.country || '').toLowerCase().includes(cityFilter.toLowerCase());
    return matchesSearch && matchesStatus && matchesActive && matchesCity;
  });

  const statusBadge = (status: string) => {
    const map: Record<string, string> = {
      verified: 'bg-emerald-950 text-emerald-300 border-emerald-800',
      pending: 'bg-amber-950 text-amber-300 border-amber-800',
      under_review: 'bg-sky-950 text-sky-300 border-sky-800',
      rejected: 'bg-rose-950 text-rose-300 border-rose-800',
      suspended: 'bg-red-950 text-red-400 border-red-800',
    };
    return map[status] || 'bg-slate-800 text-slate-300 border-slate-700';
  };

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-100">Registered Hospitals</h1>
        <p className="text-sm text-slate-400 mt-1">
          Database-registered healthcare organizations (strictly separated from external OpenStreetMap discovery records).
        </p>
      </div>

      <AdminCard>
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 mb-5">
          <div className="relative">
            <Search className="h-4 w-4 text-slate-500 absolute left-3 top-2.5" />
            <input
              type="text"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search hospital name or email..."
              className="w-full pl-9 pr-3 py-2 bg-slate-950 border border-slate-800 rounded-lg text-xs text-slate-200 focus:outline-none focus:ring-1 focus:ring-sky-500"
            />
          </div>

          <input
            type="text"
            value={cityFilter}
            onChange={(e) => setCityFilter(e.target.value)}
            placeholder="Filter by city or country..."
            className="w-full px-3 py-2 bg-slate-950 border border-slate-800 rounded-lg text-xs text-slate-200 focus:outline-none focus:ring-1 focus:ring-sky-500"
          />

          <select
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value)}
            className="px-3 py-2 bg-slate-950 border border-slate-800 rounded-lg text-xs text-slate-200 focus:outline-none"
          >
            <option value="all">All Verification Statuses</option>
            <option value="pending">Pending</option>
            <option value="under_review">Under Review</option>
            <option value="verified">Verified</option>
            <option value="rejected">Rejected</option>
            <option value="suspended">Suspended</option>
          </select>

          <select
            value={activeFilter}
            onChange={(e) => setActiveFilter(e.target.value)}
            className="px-3 py-2 bg-slate-950 border border-slate-800 rounded-lg text-xs text-slate-200 focus:outline-none"
          >
            <option value="all">All Account States</option>
            <option value="active">Active Only</option>
            <option value="inactive">Inactive Only</option>
          </select>
        </div>

        {isLoading ? (
          <div className="py-10 text-center text-xs text-slate-400">Loading hospitals...</div>
        ) : filtered.length === 0 ? (
          <div className="py-12 text-center">
            <Building className="h-10 w-10 text-slate-600 mx-auto mb-2" />
            <p className="text-sm text-slate-400">No hospitals match the selected filters.</p>
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="min-w-full divide-y divide-slate-800 text-xs">
              <thead>
                <tr className="text-left text-slate-400 uppercase tracking-wider">
                  <th className="py-3 px-3">Hospital</th>
                  <th className="py-3 px-3">Location</th>
                  <th className="py-3 px-3">Verification</th>
                  <th className="py-3 px-3">Account</th>
                  <th className="py-3 px-3">Registered</th>
                  <th className="py-3 px-3 text-right">Manage</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/70 text-slate-300">
                {filtered.map((h) => (
                  <tr key={h.id} className="hover:bg-slate-800/30">
                    <td className="py-3 px-3">
                      <p className="font-semibold text-slate-100">{h.name}</p>
                      <p className="text-[11px] text-slate-500">{h.email || h.phone || h.id}</p>
                    </td>
                    <td className="py-3 px-3">
                      <span className="flex items-center text-slate-400">
                        <MapPin className="h-3.5 w-3.5 mr-1 text-slate-500" />
                        {[h.city, h.country].filter(Boolean).join(', ') || h.address}
                      </span>
                    </td>
                    <td className="py-3 px-3">
                      <span className={`px-2 py-0.5 rounded-full text-[11px] font-medium border ${statusBadge(h.verification_status)}`}>
                        {h.verification_status.replace('_', ' ').toUpperCase()}
                      </span>
                    </td>
                    <td className="py-3 px-3">
                      <span className={h.is_active ? 'text-emerald-400' : 'text-slate-500'}>
                        {h.is_active ? 'Active' : 'Inactive'}
                      </span>
                    </td>
                    <td className="py-3 px-3 text-slate-400">
                      {new Date(h.created_at).toLocaleDateString()}
                    </td>
                    <td className="py-3 px-3 text-right">
                      <Link
                        to={`/organizations/${h.id}`}
                        className="inline-flex items-center px-2.5 py-1 rounded-lg bg-slate-800 hover:bg-slate-700 text-sky-400 font-medium"
                      >
                        Inspect <ExternalLink className="h-3 w-3 ml-1" />
                      </Link>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </AdminCard>
    </div>
  );
};
