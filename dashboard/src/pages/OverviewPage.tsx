import React from 'react';
import { Card } from '../components/Card';
import { Users, Clock, CheckCircle2, AlertCircle } from 'lucide-react';

export const OverviewPage: React.FC = () => {
  return (
    <div className="space-y-8">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Hospital Operations Overview</h1>
        <p className="text-slate-500 text-sm">Real-time status of waiting queues and service desks.</p>
      </div>

      {/* KPI Metric Cards */}
      <div className="grid grid-cols-1 md:grid-cols-4 gap-6">
        <Card>
          <div className="flex items-center justify-between">
            <div>
              <p className="text-xs font-medium text-slate-500 uppercase tracking-wider">Patients Waiting</p>
              <h3 className="text-3xl font-bold text-slate-900 mt-1">0</h3>
              <p className="text-xs text-slate-400 mt-1">Across all departments</p>
            </div>
            <div className="p-3 bg-amber-50 text-amber-600 rounded-xl">
              <Users className="h-6 w-6" />
            </div>
          </div>
        </Card>

        <Card>
          <div className="flex items-center justify-between">
            <div>
              <p className="text-xs font-medium text-slate-500 uppercase tracking-wider">Currently Serving</p>
              <h3 className="text-3xl font-bold text-slate-900 mt-1">0</h3>
              <p className="text-xs text-slate-400 mt-1">At active counters</p>
            </div>
            <div className="p-3 bg-sky-50 text-sky-600 rounded-xl">
              <Clock className="h-6 w-6" />
            </div>
          </div>
        </Card>

        <Card>
          <div className="flex items-center justify-between">
            <div>
              <p className="text-xs font-medium text-slate-500 uppercase tracking-wider">Completed Today</p>
              <h3 className="text-3xl font-bold text-slate-900 mt-1">0</h3>
              <p className="text-xs text-slate-400 mt-1">Total served sessions</p>
            </div>
            <div className="p-3 bg-emerald-50 text-emerald-600 rounded-xl">
              <CheckCircle2 className="h-6 w-6" />
            </div>
          </div>
        </Card>

        <Card>
          <div className="flex items-center justify-between">
            <div>
              <p className="text-xs font-medium text-slate-500 uppercase tracking-wider">Average Wait</p>
              <h3 className="text-3xl font-bold text-slate-900 mt-1">-- min</h3>
              <p className="text-xs text-slate-400 mt-1">Calculated dynamically</p>
            </div>
            <div className="p-3 bg-indigo-50 text-indigo-600 rounded-xl">
              <AlertCircle className="h-6 w-6" />
            </div>
          </div>
        </Card>
      </div>

      {/* Live Counter Desks */}
      <Card title="Counter Status" subtitle="Assigned staff and active queues per counter">
        <div className="py-8 text-center text-slate-500">
          <p className="text-sm">Configure departments and counters to begin routing queues in Phase 4 & 5.</p>
        </div>
      </Card>
    </div>
  );
};
