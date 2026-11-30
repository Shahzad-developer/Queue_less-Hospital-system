import React from 'react';
import { Card } from '../components/Card';
import { Button } from '../components/Button';
import { Plus, Building2 } from 'lucide-react';

export const DepartmentsPage: React.FC = () => {
  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Hospital Departments</h1>
          <p className="text-slate-500 text-sm">Manage medical departments and clinical divisions.</p>
        </div>
        <Button>
          <Plus className="h-4 w-4 mr-2" /> Add Department
        </Button>
      </div>

      <Card>
        <div className="flex flex-col items-center justify-center py-12 text-center">
          <div className="p-4 bg-sky-50 text-sky-600 rounded-full mb-3">
            <Building2 className="h-8 w-8" />
          </div>
          <h3 className="text-base font-semibold text-slate-900">Departments Configured in Database</h3>
          <p className="text-sm text-slate-500 max-w-sm mt-1">
            Department definitions are isolated per hospital tenant and managed through PostgreSQL RLS.
          </p>
        </div>
      </Card>
    </div>
  );
};
