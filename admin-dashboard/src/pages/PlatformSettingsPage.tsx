import React from 'react';
import { AdminCard } from '../components/AdminCard';
import { Sliders } from 'lucide-react';

export const PlatformSettingsPage: React.FC = () => {
  return (
    <div className="space-y-6 max-w-3xl">
      <div className="flex items-center space-x-3">
        <div className="p-2 bg-slate-800 text-sky-400 rounded-lg">
          <Sliders className="h-6 w-6" />
        </div>
        <div>
          <h1 className="text-2xl font-bold text-slate-100">Global SaaS Settings</h1>
          <p className="text-slate-400 text-sm">Configure subscription plans, rate limits, and platform parameters.</p>
        </div>
      </div>

      <AdminCard title="Platform Configuration">
        <div className="space-y-4">
          <div>
            <label className="block text-sm font-medium text-slate-300 mb-1">Platform Name</label>
            <input
              type="text"
              defaultValue="QueueLess Global SaaS"
              className="w-full px-3 py-2 bg-slate-900 border border-slate-700 rounded-lg text-slate-100 text-sm"
            />
          </div>
          <div>
            <label className="block text-sm font-medium text-slate-300 mb-1">Default Hospital Radius (km)</label>
            <input
              type="number"
              defaultValue={10}
              className="w-full px-3 py-2 bg-slate-900 border border-slate-700 rounded-lg text-slate-100 text-sm"
            />
          </div>
          <div className="pt-2">
            <button
              type="button"
              className="px-4 py-2 bg-red-600 hover:bg-red-700 text-white font-medium rounded-lg text-sm"
            >
              Update Global Parameters
            </button>
          </div>
        </div>
      </AdminCard>
    </div>
  );
};
