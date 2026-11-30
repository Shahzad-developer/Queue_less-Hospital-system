import React from 'react';
import { Card } from '../components/Card';
import { Button } from '../components/Button';

export const SettingsPage: React.FC = () => {
  return (
    <div className="space-y-6 max-w-3xl">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Hospital Organization Settings</h1>
        <p className="text-slate-500 text-sm">Configure hospital profile, address, operating hours, and timezones.</p>
      </div>

      <Card title="Hospital Profile">
        <div className="space-y-4">
          <div>
            <label className="block text-sm font-medium text-slate-700 mb-1">Organization Name</label>
            <input
              type="text"
              defaultValue="St. Jude General Hospital"
              className="w-full px-3 py-2 border border-slate-300 rounded-lg text-sm"
            />
          </div>
          <div>
            <label className="block text-sm font-medium text-slate-700 mb-1">Physical Address</label>
            <input
              type="text"
              defaultValue="742 Evergreen Terrace, Medical District"
              className="w-full px-3 py-2 border border-slate-300 rounded-lg text-sm"
            />
          </div>
          <div>
            <label className="block text-sm font-medium text-slate-700 mb-1">Timezone (for queue rollover)</label>
            <input
              type="text"
              defaultValue="America/New_York"
              className="w-full px-3 py-2 border border-slate-300 rounded-lg text-sm"
            />
          </div>
          <div className="pt-2">
            <Button>Save Settings</Button>
          </div>
        </div>
      </Card>
    </div>
  );
};
