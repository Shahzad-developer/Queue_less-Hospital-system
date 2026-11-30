import React from 'react';
import { Card } from '../components/Card';
import { BarChart3 } from 'lucide-react';

export const AnalyticsPage: React.FC = () => {
  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Queue Analytics & Performance</h1>
        <p className="text-slate-500 text-sm">Historical wait times, service durations, and throughput metrics.</p>
      </div>

      <Card>
        <div className="flex flex-col items-center justify-center py-12 text-center">
          <div className="p-4 bg-sky-50 text-sky-600 rounded-full mb-3">
            <BarChart3 className="h-8 w-8" />
          </div>
          <h3 className="text-base font-semibold text-slate-900">Analytical Metrics</h3>
          <p className="text-sm text-slate-500 max-w-sm mt-1">
            Provides reports on peak hours, counter throughput, and average patient waiting times.
          </p>
        </div>
      </Card>
    </div>
  );
};
