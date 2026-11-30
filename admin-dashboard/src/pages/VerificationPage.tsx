import React from 'react';
import { AdminCard } from '../components/AdminCard';
import { CheckCircle } from 'lucide-react';

export const VerificationPage: React.FC = () => {
  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-100">Hospital Verification & KYC</h1>
        <p className="text-slate-400 text-sm">Review healthcare provider credentials before enabling live virtual queues.</p>
      </div>

      <AdminCard>
        <div className="flex flex-col items-center justify-center py-12 text-center">
          <div className="p-4 bg-slate-700 text-amber-400 rounded-full mb-3">
            <CheckCircle className="h-8 w-8" />
          </div>
          <h3 className="text-base font-semibold text-slate-100">Verification Pipeline</h3>
          <p className="text-sm text-slate-400 max-w-sm mt-1">
            Only verified hospitals can offer virtual queues to mobile patients, ensuring fraudulent listings are eliminated.
          </p>
        </div>
      </AdminCard>
    </div>
  );
};
