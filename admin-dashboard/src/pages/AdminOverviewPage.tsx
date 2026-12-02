import React, { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { Link } from 'react-router-dom';
import { Building, CheckCircle2, Clock, XCircle, Ban, Users, Ticket, Activity, ShieldAlert } from 'lucide-react';
import { AdminCard } from '../components/AdminCard';
import { adminApi } from '../services/adminApi';

export const AdminOverviewPage: React.FC = () => {
  const [dateRangeDays, setDateRangeDays] = useState<number>(30);

  const startDate = new Date(Date.now() - dateRangeDays * 86400000).toISOString();
  const endDate = new Date().toISOString();

  const { data: stats, isLoading } = useQuery({
    queryKey: ['platform-overview-stats', dateRangeDays],
    queryFn: () => adminApi.getPlatformOverviewStats(startDate, endDate),
  });

  const { data: recentLogs = [] } = useQuery({
    queryKey: ['admin-recent-audit-logs'],
    queryFn: () => adminApi.getAuditLogs(),
  });

  const metricCards = [
    { label: 'Total Hospitals', value: stats?.total_hospitals ?? 0, icon: Building, color: 'text-sky-400' },
    { label: 'Verified Hospitals', value: stats?.verified_hospitals ?? 0, icon: CheckCircle2, color: 'text-emerald-400' },
    { label: 'Pending Verification', value: stats?.pending_verifications ?? 0, icon: Clock, color: 'text-amber-400' },
    { label: 'Rejected Hospitals', value: stats?.rejected_hospitals ?? 0, icon: XCircle, color: 'text-rose-400' },
    { label: 'Suspended Hospitals', value: stats?.suspended_hospitals ?? 0, icon: Ban, color: 'text-red-500' },
    { label: 'Active Businesses', value: stats?.active_businesses ?? 0, icon: Activity, color: 'text-teal-400' },
    { label: 'Registered Customers', value: stats?.total_customers ?? 0, icon: Users, color: 'text-indigo-400' },
    { label: 'Hospital Owners', value: stats?.total_hospital_owners ?? 0, icon: ShieldAlert, color: 'text-purple-400' },
    { label: 'Hospital Staff', value: stats?.total_hospital_staff ?? 0, icon: Users, color: 'text-cyan-400' },
    { label: 'Tickets Today', value: stats?.tickets_today ?? 0, icon: Ticket, color: 'text-amber-300' },
    { label: `Tickets (${dateRangeDays}d)`, value: stats?.total_tickets ?? 0, icon: Ticket, color: 'text-sky-300' },
    { label: 'Active Queues', value: stats?.active_queues ?? 0, icon: Activity, color: 'text-emerald-300' },
    { label: `Completed (${dateRangeDays}d)`, value: stats?.completed_tickets ?? 0, icon: CheckCircle2, color: 'text-green-400' },
  ];

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-100">Platform Overview</h1>
          <p className="text-sm text-slate-400 mt-1">
            Live multi-tenant healthcare ecosystem telemetry from PostgreSQL.
          </p>
        </div>

        <div className="flex items-center space-x-2">
          {[7, 30, 90].map((days) => (
            <button
              key={days}
              type="button"
              onClick={() => setDateRangeDays(days)}
              className={`px-3 py-1.5 rounded-lg text-xs font-semibold border transition ${
                dateRangeDays === days
                  ? 'bg-sky-600 text-white border-sky-500'
                  : 'bg-slate-900 text-slate-400 border-slate-800 hover:text-slate-200'
              }`}
            >
              Last {days}d
            </button>
          ))}
        </div>
      </div>

      {isLoading ? (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
          {[1, 2, 3, 4, 5, 6, 7, 8].map((i) => (
            <div key={i} className="h-24 rounded-xl bg-slate-900 border border-slate-800 animate-pulse" />
          ))}
        </div>
      ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
          {metricCards.map((m) => (
            <AdminCard key={m.label}>
              <div className="flex items-center justify-between">
                <div>
                  <p className="text-xs font-medium text-slate-400 uppercase tracking-wider">{m.label}</p>
                  <p className="text-2xl font-bold text-slate-100 mt-1">{m.value.toLocaleString()}</p>
                </div>
                <div className="p-2.5 rounded-xl bg-slate-800/80 border border-slate-700/50">
                  <m.icon className={`h-5 w-5 ${m.color}`} />
                </div>
              </div>
            </AdminCard>
          ))}
        </div>
      )}

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <AdminCard title="Pending KYC Verification Queue">
          <p className="text-sm text-slate-400 mb-4">
            Hospitals awaiting document verification before appearing as verified QueueLess partners.
          </p>
          <div className="flex items-center justify-between p-4 rounded-xl bg-slate-950 border border-slate-800">
            <div>
              <p className="text-lg font-bold text-amber-400">{stats?.pending_verifications ?? 0} Pending Requests</p>
              <p className="text-xs text-slate-500">Review licenses, certificates, and official contacts</p>
            </div>
            <Link
              to="/verifications"
              className="px-4 py-2 bg-sky-600 hover:bg-sky-500 text-white text-xs font-semibold rounded-lg"
            >
              Review Requests
            </Link>
          </div>
        </AdminCard>

        <AdminCard title="Recent Administrative Activity">
          {recentLogs.length === 0 ? (
            <p className="text-sm text-slate-500 py-4">No administrative audit events recorded yet.</p>
          ) : (
            <div className="divide-y divide-slate-800">
              {recentLogs.slice(0, 5).map((log) => (
                <div key={log.id} className="py-2.5 flex items-center justify-between text-xs">
                  <div>
                    <span className="font-semibold text-sky-400">{log.action}</span>
                    <span className="text-slate-400 ml-2">
                      ({log.entity_type}{log.business_name ? ` · ${log.business_name}` : ''})
                    </span>
                  </div>
                  <span className="text-slate-500">
                    {new Date(log.created_at).toLocaleString()}
                  </span>
                </div>
              ))}
            </div>
          )}
        </AdminCard>
      </div>
    </div>
  );
};
