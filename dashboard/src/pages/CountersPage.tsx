import React from 'react';
import { Card } from '../components/Card';
import { Button } from '../components/Button';
import { Plus, Layers } from 'lucide-react';

export const CountersPage: React.FC = () => {
  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Reception & Service Counters</h1>
          <p className="text-slate-500 text-sm">Configure physical desks, consultation rooms, and staff assignments.</p>
        </div>
        <Button>
          <Plus className="h-4 w-4 mr-2" /> Add Counter
        </Button>
      </div>

      <Card>
        <div className="flex flex-col items-center justify-center py-12 text-center">
          <div className="p-4 bg-sky-50 text-sky-600 rounded-full mb-3">
            <Layers className="h-8 w-8" />
          </div>
          <h3 className="text-base font-semibold text-slate-900">Physical Counter Desks</h3>
          <p className="text-sm text-slate-500 max-w-sm mt-1">
            Counters are assigned to specific queues and staff members to call and serve patients.
          </p>
        </div>
      </Card>
    </div>
  );
};
