import React from 'react';
import { AdminCard } from '../components/AdminCard';
import { Building, Users, Activity, ShieldCheck } from 'lucide-react';

export const AdminOverviewPage: React.FC = () => {
  return (
    <div className="space-y-8">
      <div>
        <h1 className="text-2xl font-bold text-slate-100">Global System Overview</h1>
        <p className="text-slate-400 text-sm">Platform-wide health, verified hospitals, and active queue throughput.</p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-4 gap-6">
        <AdminCard>
          <div className="flex items-center justify-between">
            <div>
              <p className="text-xs font-medium text-slate-400 uppercase tracking-wider">Total Hospitals</p>
              <h3 className="text-3xl font-bold text-slate-100 mt-1">0</h3>
              <p className="text-xs text-slate-500 mt-1">Registered businesses</p>
            </div>
            <div className="p-3 bg-sky-500/10 text-sky-400 rounded-xl border border-sky-500/20">
              <Building className="h-6 w-6" />
            </div>
          </div>
        </AdminCard>

        <AdminCard>
          <div className="flex items-center justify-between">
            <div>
              <p className="text-xs font-medium text-slate-400 uppercase tracking-wider">Pending Verification</p>
              <h3 className="text-3xl font-bold text-slate-100 mt-1">0</h3>
              <p className="text-xs text-slate-500 mt-1">Hospital KYC reviews</p>
            </div>
            <div className="p-3 bg-amber-500/10 text-amber-400 rounded-xl border border-amber-500/20">
              <ShieldCheck className="h-6 w-6" />
            </div>
          </div>
        </AdminCard>

        <AdminCard>
          <div className="flex items-center justify-between">
            <div>
              <p className="text-xs font-medium text-slate-400 uppercase tracking-wider">Total Users</p>
              <h3 className="text-3xl font-bold text-slate-100 mt-1">0</h3>
              <p className="text-xs text-slate-500 mt-1">Patients & Hospital Staff</p>
            </div>
            <div className="p-3 bg-indigo-500/10 text-indigo-400 rounded-xl border border-indigo-500/20">
              <Users className="h-6 w-6" />
            </div>
          </div>
        </AdminCard>

        <AdminCard>
          <div className="flex items-center justify-between">
            <div>
              <p className="text-xs font-medium text-slate-400 uppercase tracking-wider">Active Queues</p>
              <h3 className="text-3xl font-bold text-slate-100 mt-1">0</h3>
              <p className="text-xs text-slate-500 mt-1">Across all tenants</p>
            </div>
            <div className="p-3 bg-emerald-500/10 text-emerald-400 rounded-xl border border-emerald-500/20">
              <Activity className="h-6 w-6" />
            </div>
          </div>
        </AdminCard>
      </div>

      <AdminCard title="Multi-Tenant Health & Status" subtitle="System infrastructure status">
        <div className="py-8 text-center text-slate-400 text-sm">
          Platform administration initialized. Tenant verification and management configured for Phase 6.
        </div>
      </AdminCard>
    </div>
  );
};
