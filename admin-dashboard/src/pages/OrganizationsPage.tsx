import React from 'react';
import { AdminCard } from '../components/AdminCard';
import { Building } from 'lucide-react';

export const OrganizationsPage: React.FC = () => {
  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-100">Registered Organizations</h1>
        <p className="text-slate-400 text-sm">Manage hospital tenants, activation status, and data partitions.</p>
      </div>

      <AdminCard>
        <div className="flex flex-col items-center justify-center py-12 text-center">
          <div className="p-4 bg-slate-700 text-sky-400 rounded-full mb-3">
            <Building className="h-8 w-8" />
          </div>
          <h3 className="text-base font-semibold text-slate-100">Multi-Tenant Organization Registry</h3>
          <p className="text-sm text-slate-400 max-w-sm mt-1">
            Activate, suspend, or configure hospitals and ensure strict data separation between healthcare providers.
          </p>
        </div>
      </AdminCard>
    </div>
  );
};
