import React from 'react';
import { Card } from '../components/Card';
import { Button } from '../components/Button';
import { Badge } from '../components/Badge';
import { Bell, Play, Check, XCircle } from 'lucide-react';

export const QueueManagementPage: React.FC = () => {
  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Queue Operations</h1>
          <p className="text-slate-500 text-sm">Call next patients, start serving, and update queue tickets in real time.</p>
        </div>
        <div className="flex space-x-3">
          <Button variant="outline">Pause Queue</Button>
          <Button variant="primary">
            <Bell className="h-4 w-4 mr-2" />
            Call Next Patient
          </Button>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Active Ticket Banner */}
        <div className="lg:col-span-1">
          <Card title="Counter Active Ticket" subtitle="Assigned to your desk">
            <div className="bg-slate-50 border border-slate-200 rounded-xl p-6 text-center">
              <Badge variant="warning">NO PATIENT CURRENTLY CALLED</Badge>
              <p className="text-xs text-slate-500 mt-4">
                Click &quot;Call Next Patient&quot; to atomically claim the next waiting ticket from PostgreSQL.
              </p>
              <div className="mt-6 flex justify-center space-x-2">
                <Button size="sm" variant="outline" disabled>
                  <Play className="h-4 w-4 mr-1" /> Start Serving
                </Button>
                <Button size="sm" variant="outline" disabled>
                  <Check className="h-4 w-4 mr-1" /> Complete
                </Button>
                <Button size="sm" variant="danger" disabled>
                  <XCircle className="h-4 w-4 mr-1" /> Skip
                </Button>
              </div>
            </div>
          </Card>
        </div>

        {/* Waiting Tickets List */}
        <div className="lg:col-span-2">
          <Card title="Waiting Patients Queue" subtitle="Ordered chronologically by join sequence">
            <div className="border border-slate-200 rounded-lg overflow-hidden">
              <table className="min-w-full divide-y divide-slate-200 text-sm">
                <thead className="bg-slate-50">
                  <tr>
                    <th className="px-4 py-3 text-left font-semibold text-slate-600">Ticket #</th>
                    <th className="px-4 py-3 text-left font-semibold text-slate-600">Service</th>
                    <th className="px-4 py-3 text-left font-semibold text-slate-600">Joined At</th>
                    <th className="px-4 py-3 text-left font-semibold text-slate-600">Est. Wait</th>
                    <th className="px-4 py-3 text-left font-semibold text-slate-600">Status</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-200 bg-white">
                  <tr>
                    <td colSpan={5} className="px-4 py-8 text-center text-slate-400">
                      No patients currently waiting in this queue.
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </Card>
        </div>
      </div>
    </div>
  );
};
