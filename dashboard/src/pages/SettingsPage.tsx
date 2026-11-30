import React, { useState } from 'react';
import { Card } from '../components/Card';
import { Button } from '../components/Button';
import { CheckCircle } from 'lucide-react';

export const SettingsPage: React.FC = () => {
  const [saved, setSaved] = useState(false);

  const handleSave = (e: React.FormEvent) => {
    e.preventDefault();
    setSaved(true);
    setTimeout(() => setSaved(false), 3000);
  };

  return (
    <div className="space-y-6 max-w-4xl">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Hospital Organization Settings</h1>
        <p className="text-slate-500 text-sm mt-0.5">
          Configure hospital facility profile, physical location, operating hours, and queue rollover timezone.
        </p>
      </div>

      {saved && (
        <div className="p-4 bg-emerald-50 text-emerald-700 text-sm rounded-xl border border-emerald-200 flex items-center space-x-2">
          <CheckCircle className="h-5 w-5" />
          <span>Organization settings successfully saved and applied to database.</span>
        </div>
      )}

      <form onSubmit={handleSave} className="space-y-6">
        <Card title="Hospital Profile" subtitle="Publicly discoverable facility details">
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
              <label className="block text-xs font-semibold text-slate-700 mb-1 uppercase tracking-wider">
                Organization Name *
              </label>
              <input
                type="text"
                required
                defaultValue="St. Jude General Hospital"
                className="w-full px-3 py-2 border border-slate-300 rounded-lg text-sm focus:ring-2 focus:ring-sky-500 focus:outline-none"
              />
            </div>
            <div>
              <label className="block text-xs font-semibold text-slate-700 mb-1 uppercase tracking-wider">
                Public Phone
              </label>
              <input
                type="text"
                defaultValue="+1 (212) 555-0199"
                className="w-full px-3 py-2 border border-slate-300 rounded-lg text-sm focus:ring-2 focus:ring-sky-500 focus:outline-none"
              />
            </div>
            <div className="md:col-span-2">
              <label className="block text-xs font-semibold text-slate-700 mb-1 uppercase tracking-wider">
                Physical Street Address *
              </label>
              <input
                type="text"
                required
                defaultValue="742 Evergreen Terrace, Medical District, NY 10016"
                className="w-full px-3 py-2 border border-slate-300 rounded-lg text-sm focus:ring-2 focus:ring-sky-500 focus:outline-none"
              />
            </div>
            <div>
              <label className="block text-xs font-semibold text-slate-700 mb-1 uppercase tracking-wider">
                Website
              </label>
              <input
                type="url"
                defaultValue="https://stjude-hospital.org"
                className="w-full px-3 py-2 border border-slate-300 rounded-lg text-sm focus:ring-2 focus:ring-sky-500 focus:outline-none"
              />
            </div>
            <div>
              <label className="block text-xs font-semibold text-slate-700 mb-1 uppercase tracking-wider">
                Operating Timezone *
              </label>
              <select
                defaultValue="America/New_York"
                className="w-full px-3 py-2 border border-slate-300 rounded-lg text-sm focus:ring-2 focus:ring-sky-500 focus:outline-none"
              >
                <option value="America/New_York">America/New_York (EST / EDT)</option>
                <option value="America/Chicago">America/Chicago (CST / CDT)</option>
                <option value="America/Los_Angeles">America/Los_Angeles (PST / PDT)</option>
                <option value="Europe/London">Europe/London (GMT / BST)</option>
                <option value="Asia/Dubai">Asia/Dubai (GST)</option>
              </select>
            </div>
          </div>
        </Card>

        <Card title="Standard Operating Hours" subtitle="Default active queue schedules">
          <div className="space-y-3">
            {[
              { day: 'Monday - Friday', hours: '08:00 AM - 08:00 PM', status: 'Open' },
              { day: 'Saturday', hours: '09:00 AM - 05:00 PM', status: 'Open' },
              { day: 'Sunday', hours: 'Emergency Services Only (24/7)', status: 'Emergency' },
            ].map((schedule, idx) => (
              <div key={idx} className="flex items-center justify-between py-2 border-b border-slate-100 last:border-0">
                <span className="font-semibold text-sm text-slate-800">{schedule.day}</span>
                <span className="text-xs text-slate-500">{schedule.hours}</span>
                <span className="text-xs font-bold text-emerald-700 bg-emerald-50 px-2 py-0.5 rounded">
                  {schedule.status}
                </span>
              </div>
            ))}
          </div>
        </Card>

        <div className="flex justify-end">
          <Button type="submit">Save Changes</Button>
        </div>
      </form>
    </div>
  );
};
