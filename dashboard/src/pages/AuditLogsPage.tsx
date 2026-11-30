import React from 'react';
import { useQuery } from '@tanstack/react-query';
import { Card } from '../components/Card';
import { RefreshCw } from 'lucide-react';
import { api } from '../services/api';

export const AuditLogsPage: React.FC = () => {
  const { data: logs = [], isLoading, refetch } = useQuery({
    queryKey: ['audit-logs'],
    queryFn: () => api.getAuditLogs(),
  });

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Hospital Audit & Security Trail</h1>
          <p className="text-slate-500 text-sm mt-0.5">
            Immutable log of all administrative actions, queue creations, calls, and member invitations.
          </p>
        </div>
        <button
          onClick={() => refetch()}
          className="p-2 border border-slate-300 rounded-lg text-slate-600 hover:bg-slate-50 flex items-center text-xs font-semibold"
        >
          <RefreshCw className="h-4 w-4 mr-1.5" /> Refresh Log
        </button>
      </div>

      <Card
        title={`Audit Events (${logs.length})`}
        subtitle="Chronological audit records protected against client modifications"
      >
        <div className="border border-slate-200 rounded-xl overflow-hidden mt-2">
          <table className="min-w-full divide-y divide-slate-200 text-sm">
            <thead className="bg-slate-50">
              <tr>
                <th className="px-5 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                  Timestamp
                </th>
                <th className="px-5 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                  Actor
                </th>
                <th className="px-5 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                  Action
                </th>
                <th className="px-5 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                  Entity
                </th>
                <th className="px-5 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                  Metadata
                </th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200 bg-white">
              {isLoading ? (
                <tr>
                  <td colSpan={5} className="px-5 py-8 text-center text-slate-400">
                    Loading audit trail...
                  </td>
                </tr>
              ) : logs.length === 0 ? (
                <tr>
                  <td colSpan={5} className="px-5 py-12 text-center text-slate-400">
                    No audit records recorded yet.
                  </td>
                </tr>
              ) : (
                logs.map((log) => (
                  <tr key={log.id} className="hover:bg-slate-50/80 transition-colors">
                    <td className="px-5 py-3.5 whitespace-nowrap text-slate-500 text-xs font-mono">
                      {new Date(log.created_at).toLocaleString()}
                    </td>
                    <td className="px-5 py-3.5 whitespace-nowrap font-medium text-slate-800 text-xs">
                      {log.actor_name || 'System Operator'}
                    </td>
                    <td className="px-5 py-3.5 whitespace-nowrap">
                      <span className="font-mono text-xs font-bold text-slate-700 bg-slate-100 px-2 py-0.5 rounded">
                        {log.action}
                      </span>
                    </td>
                    <td className="px-5 py-3.5 whitespace-nowrap text-slate-600 text-xs capitalize">
                      {log.entity_type}
                    </td>
                    <td className="px-5 py-3.5 text-slate-400 text-xs font-mono max-w-xs truncate">
                      {JSON.stringify(log.metadata)}
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </Card>
    </div>
  );
};
