import React from 'react';
import { AdminCard } from '../components/AdminCard';
import { BarChart } from 'lucide-react';

export const PlatformAnalyticsPage: React.FC = () => {
  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-100">Platform Analytics</h1>
        <p className="text-slate-400 text-sm">System load, aggregate queues, and cross-organization throughput.</p>
      </div>

      <AdminCard>
        <div className="flex flex-col items-center justify-center py-12 text-center">
          <div className="p-4 bg-slate-700 text-emerald-400 rounded-full mb-3">
            <BarChart className="h-8 w-8" />
          </div>
          <h3 className="text-base font-semibold text-slate-100">SaaS Platform Statistics</h3>
          <p className="text-sm text-slate-400 max-w-sm mt-1">
            Monitors system-wide queue activity, concurrency rates, and platform subscription usage.
          </p>
        </div>
      </AdminCard>
    </div>
  );
};
