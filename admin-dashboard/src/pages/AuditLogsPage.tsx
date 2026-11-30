import React from 'react';
import { AdminCard } from '../components/AdminCard';
import { FileText } from 'lucide-react';

export const AuditLogsPage: React.FC = () => {
  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-100">Platform Audit Logs</h1>
        <p className="text-slate-400 text-sm">Immutable records of administrative actions, logins, and permission changes.</p>
      </div>

      <AdminCard>
        <div className="flex flex-col items-center justify-center py-12 text-center">
          <div className="p-4 bg-slate-700 text-red-400 rounded-full mb-3">
            <FileText className="h-8 w-8" />
          </div>
          <h3 className="text-base font-semibold text-slate-100">Security & Compliance Trails</h3>
          <p className="text-sm text-slate-400 max-w-sm mt-1">
            All database modifications performed by platform administrators and hospital owners are recorded here.
          </p>
        </div>
      </AdminCard>
    </div>
  );
};
