import React from 'react';
import { useQuery } from '@tanstack/react-query';
import { AdminCard } from '../components/AdminCard';
import { adminApi } from '../services/adminApi';

export const PlatformAnalyticsPage: React.FC = () => {
  const { data: stats, isLoading } = useQuery({
    queryKey: ['platform-overview-stats', 30],
    queryFn: () => adminApi.getPlatformOverviewStats(),
  });

  const { data: hospitals = [] } = useQuery({
    queryKey: ['admin-hospitals'],
    queryFn: () => adminApi.getHospitals(),
  });

  const verificationRate =
    stats && stats.total_hospitals > 0
      ? Math.round((stats.verified_hospitals / stats.total_hospitals) * 100)
      : 0;

  const completionRate =
    stats && stats.total_tickets > 0
      ? Math.round((stats.completed_tickets / stats.total_tickets) * 100)
      : 0;

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-100">Platform Analytics</h1>
        <p className="text-sm text-slate-400 mt-1">
          Live metrics computed directly from PostgreSQL records. No extrapolated or fictional historical trends.
        </p>
      </div>

      {isLoading ? (
        <p className="text-xs text-slate-400">Loading platform analytics...</p>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
          <AdminCard title="Hospital Verification Rate">
            <p className="text-3xl font-bold text-emerald-400">{verificationRate}%</p>
            <p className="text-xs text-slate-500 mt-1">
              {stats?.verified_hospitals ?? 0} verified out of {stats?.total_hospitals ?? 0} registered
            </p>
          </AdminCard>

          <AdminCard title="Ticket Completion Rate (30d)">
            <p className="text-3xl font-bold text-sky-400">{completionRate}%</p>
            <p className="text-xs text-slate-500 mt-1">
              {stats?.completed_tickets ?? 0} completed out of {stats?.total_tickets ?? 0} generated
            </p>
          </AdminCard>

          <AdminCard title="Active Platform Queues">
            <p className="text-3xl font-bold text-indigo-400">{stats?.active_queues ?? 0}</p>
            <p className="text-xs text-slate-500 mt-1">Across {stats?.active_businesses ?? 0} active hospitals</p>
          </AdminCard>

          <AdminCard title="Registered Users">
            <p className="text-3xl font-bold text-amber-400">{stats?.total_customers ?? 0}</p>
            <p className="text-xs text-slate-500 mt-1">
              Including {stats?.total_hospital_owners ?? 0} owners & {stats?.total_hospital_staff ?? 0} staff
            </p>
          </AdminCard>
        </div>
      )}

      <AdminCard title="Geographic Country Distribution (Registered Hospitals)">
        {hospitals.length === 0 ? (
          <p className="text-xs text-slate-500 py-4">No hospital records available yet.</p>
        ) : (
          <div className="space-y-2 text-xs">
            {Object.entries(
              hospitals.reduce<Record<string, number>>((acc, h) => {
                const key = h.country || 'Unspecified';
                acc[key] = (acc[key] || 0) + 1;
                return acc;
              }, {})
            ).map(([country, count]) => (
              <div key={country} className="flex items-center justify-between p-2.5 rounded-lg bg-slate-950 border border-slate-800">
                <span className="font-medium text-slate-200">{country}</span>
                <span className="font-bold text-sky-400">{count} hospitals</span>
              </div>
            ))}
          </div>
        )}
      </AdminCard>
    </div>
  );
};
