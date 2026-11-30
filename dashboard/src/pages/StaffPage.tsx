import React from 'react';
import { Card } from '../components/Card';
import { Button } from '../components/Button';
import { Plus, Users } from 'lucide-react';

export const StaffPage: React.FC = () => {
  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Staff Members & Roles</h1>
          <p className="text-slate-500 text-sm">Manage Owners, Managers, and Counter Staff for your facility.</p>
        </div>
        <Button>
          <Plus className="h-4 w-4 mr-2" /> Invite Staff Member
        </Button>
      </div>

      <Card>
        <div className="flex flex-col items-center justify-center py-12 text-center">
          <div className="p-4 bg-sky-50 text-sky-600 rounded-full mb-3">
            <Users className="h-8 w-8" />
          </div>
          <h3 className="text-base font-semibold text-slate-900">Role-Based Access Control</h3>
          <p className="text-sm text-slate-500 max-w-sm mt-1">
            Staff members can only view and manage queues belonging to this specific hospital organization.
          </p>
        </div>
      </Card>
    </div>
  );
};
