import React, { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { Card } from '../components/Card';
import { Badge } from '../components/Badge';
import { Search, RefreshCw } from 'lucide-react';
import { api } from '../services/api';

export const PatientsPage: React.FC = () => {
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState<string>('all');

  const { data: tickets = [], isLoading, refetch } = useQuery({
    queryKey: ['all-patients'],
    queryFn: () => api.getActiveTickets(),
  });

  const filteredTickets = tickets.filter((t) => {
    const matchesSearch =
      t.ticket_number.toLowerCase().includes(search.toLowerCase()) ||
      (t.customer_name && t.customer_name.toLowerCase().includes(search.toLowerCase()));

    const matchesStatus = statusFilter === 'all' || t.status === statusFilter;

    return matchesSearch && matchesStatus;
  });

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Patient & Ticket Records</h1>
          <p className="text-slate-500 text-sm mt-0.5">
            Search, inspect, and track patient tickets across all hospital departments and services.
          </p>
        </div>
        <div className="flex items-center space-x-3">
          <select
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value)}
            className="px-3 py-2 border border-slate-300 rounded-lg text-sm bg-white font-medium text-slate-700 focus:outline-none"
          >
            <option value="all">All Statuses</option>
            <option value="waiting">Waiting Only</option>
            <option value="called">Called Only</option>
            <option value="serving">Currently Serving</option>
            <option value="completed">Completed</option>
            <option value="cancelled">Cancelled</option>
          </select>
        </div>
      </div>

      <Card
        title={`Patient Tickets (${filteredTickets.length})`}
        action={
          <div className="flex items-center space-x-2">
            <div className="relative w-64">
              <Search className="h-4 w-4 absolute left-2.5 top-2.5 text-slate-400" />
              <input
                type="text"
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                placeholder="Search ticket # or name..."
                className="w-full pl-8 pr-3 py-1.5 border border-slate-300 rounded-lg text-xs focus:ring-2 focus:ring-sky-500 focus:outline-none"
              />
            </div>
            <button
              onClick={() => refetch()}
              className="p-1.5 border border-slate-300 rounded-lg text-slate-500 hover:bg-slate-50"
            >
              <RefreshCw className="h-4 w-4" />
            </button>
          </div>
        }
      >
        <div className="border border-slate-200 rounded-xl overflow-hidden mt-2">
          <table className="min-w-full divide-y divide-slate-200 text-sm">
            <thead className="bg-slate-50">
              <tr>
                <th className="px-5 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                  Ticket #
                </th>
                <th className="px-5 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                  Patient
                </th>
                <th className="px-5 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                  Service & Queue
                </th>
                <th className="px-5 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                  Joined At
                </th>
                <th className="px-5 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                  Status
                </th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200 bg-white">
              {isLoading ? (
                <tr>
                  <td colSpan={5} className="px-5 py-8 text-center text-slate-400">
                    Loading records...
                  </td>
                </tr>
              ) : filteredTickets.length === 0 ? (
                <tr>
                  <td colSpan={5} className="px-5 py-12 text-center text-slate-400">
                    No tickets match the selected criteria.
                  </td>
                </tr>
              ) : (
                filteredTickets.map((t) => (
                  <tr key={t.id} className="hover:bg-slate-50/80 transition-colors">
                    <td className="px-5 py-3.5 whitespace-nowrap">
                      <span className="font-mono font-bold text-sky-700 bg-sky-50 px-2.5 py-1 rounded">
                        {t.ticket_number}
                      </span>
                    </td>
                    <td className="px-5 py-3.5 whitespace-nowrap font-medium text-slate-800">
                      {t.customer_name || 'Patient'}
                    </td>
                    <td className="px-5 py-3.5 whitespace-nowrap text-slate-600 text-xs">
                      {t.service_name || 'General Consultation'}
                    </td>
                    <td className="px-5 py-3.5 whitespace-nowrap text-slate-500 text-xs">
                      {new Date(t.joined_at).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                    </td>
                    <td className="px-5 py-3.5 whitespace-nowrap">
                      <Badge
                        variant={
                          t.status === 'serving'
                            ? 'info'
                            : t.status === 'called'
                            ? 'warning'
                            : t.status === 'completed'
                            ? 'success'
                            : t.status === 'cancelled'
                            ? 'danger'
                            : 'default'
                        }
                      >
                        {t.status.toUpperCase()}
                      </Badge>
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
