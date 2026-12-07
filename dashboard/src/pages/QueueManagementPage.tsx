import React, { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { Card } from '../components/Card';
import { Button } from '../components/Button';
import { Badge } from '../components/Badge';
import {
  Bell,
  Play,
  Check,
  Plus,
  Search,
  Clock,
  Layers,
  AlertTriangle,
  RefreshCw,
} from 'lucide-react';
import { api } from '../services/api';
import { useRealtimeQueue } from '../hooks/useRealtimeQueue';
import { QueueConfigModal } from '../components/QueueConfigModal';

export const QueueManagementPage: React.FC = () => {
  const queryClient = useQueryClient();
  const [selectedCounterId, setSelectedCounterId] = useState<string>('');
  const [selectedQueueId, setSelectedQueueId] = useState<string>('');
  const [searchFilter, setSearchFilter] = useState('');
  const [isQueueModalOpen, setIsQueueModalOpen] = useState(false);
  const [actionError, setActionError] = useState<string | null>(null);

  // Subscribe to live Supabase Realtime changes
  useRealtimeQueue();

  // Queries
  const { data: counters = [] } = useQuery({
    queryKey: ['counters'],
    queryFn: () => api.getCounters(),
  });

  const { data: queues = [] } = useQuery({
    queryKey: ['queues'],
    queryFn: () => api.getQueues(),
  });

  React.useEffect(() => {
    if (!selectedCounterId && counters.length > 0) {
      setSelectedCounterId(counters[0].id);
    }
  }, [counters, selectedCounterId]);

  React.useEffect(() => {
    if (!selectedQueueId && queues.length > 0) {
      setSelectedQueueId(queues[0].id);
    }
  }, [queues, selectedQueueId]);

  const { data: departments = [] } = useQuery({
    queryKey: ['departments'],
    queryFn: () => api.getDepartments(),
  });

  const { data: services = [] } = useQuery({
    queryKey: ['services'],
    queryFn: () => api.getServices(),
  });

  const {
    data: activeTickets = [],
    isLoading,
    refetch,
  } = useQuery({
    queryKey: ['active-tickets'],
    queryFn: () => api.getActiveTickets(),
    refetchInterval: 10000, // Periodic fallback polling
  });

  // Ticket currently assigned/called at this counter
  const counterActiveTicket = activeTickets.find(
    (t) => t.counter_id === selectedCounterId && (t.status === 'called' || t.status === 'serving')
  );

  // Waiting tickets
  const waitingTickets = activeTickets.filter((t) => t.status === 'waiting');
  const filteredWaiting = waitingTickets.filter(
    (t) =>
      t.ticket_number.toLowerCase().includes(searchFilter.toLowerCase()) ||
      (t.customer_name && t.customer_name.toLowerCase().includes(searchFilter.toLowerCase()))
  );

  // Concurrency-safe mutations
  const callNextMutation = useMutation({
    mutationFn: () => api.callNextCustomer(selectedCounterId, selectedQueueId),
    onSuccess: (data: any) => {
      setActionError(null);
      if (data?.data && !data.data.success) {
        setActionError(data.data.message || 'No waiting customers in this queue.');
      }
      queryClient.invalidateQueries({ queryKey: ['active-tickets'] });
    },
    onError: (err: any) => setActionError(err.message),
  });

  const startServingMutation = useMutation({
    mutationFn: (ticketId: string) => api.startServing(ticketId),
    onSuccess: () => {
      setActionError(null);
      queryClient.invalidateQueries({ queryKey: ['active-tickets'] });
    },
    onError: (err: any) => setActionError(err.message),
  });

  const completeMutation = useMutation({
    mutationFn: (ticketId: string) => api.completeTicket(ticketId),
    onSuccess: () => {
      setActionError(null);
      queryClient.invalidateQueries({ queryKey: ['active-tickets'] });
    },
    onError: (err: any) => setActionError(err.message),
  });

  const skipMutation = useMutation({
    mutationFn: (ticketId: string) => api.skipTicket(ticketId, 'Skipped by staff'),
    onSuccess: () => {
      setActionError(null);
      queryClient.invalidateQueries({ queryKey: ['active-tickets'] });
    },
    onError: (err: any) => setActionError(err.message),
  });

  const noShowMutation = useMutation({
    mutationFn: (ticketId: string) => api.markNoShow(ticketId, 'Customer did not show up'),
    onSuccess: () => {
      setActionError(null);
      queryClient.invalidateQueries({ queryKey: ['active-tickets'] });
    },
    onError: (err: any) => setActionError(err.message),
  });

  return (
    <div className="space-y-6">
      {/* Top Header & Counter Select Bar */}
      <div className="flex flex-col md:flex-row md:items-center justify-between gap-4 bg-white p-6 rounded-xl border border-slate-200 shadow-sm">
        <div>
          <div className="flex items-center space-x-2">
            <h1 className="text-2xl font-bold text-slate-900">Live Queue Desk</h1>
            <span className="inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold bg-emerald-100 text-emerald-800 animate-pulse">
              ● Live Realtime Sync
            </span>
          </div>
          <p className="text-slate-500 text-sm mt-0.5">
            Call waiting patients, update states via concurrency-safe RPCs, and monitor desk throughput.
          </p>
        </div>

        <div className="flex items-center space-x-3">
          <div>
            <label className="block text-xs font-semibold text-slate-500 uppercase tracking-wider mb-1">
              Active Counter Desk
            </label>
            <div className="relative">
              <select
                value={selectedCounterId}
                onChange={(e) => setSelectedCounterId(e.target.value)}
                className="pl-3 pr-8 py-2 bg-slate-50 border border-slate-300 rounded-lg text-sm font-semibold text-slate-900 focus:ring-2 focus:ring-sky-500 focus:outline-none"
              >
                {counters.map((c) => (
                  <option key={c.id} value={c.id}>
                    {c.counter_number} - {c.name} ({c.status})
                  </option>
                ))}
              </select>
            </div>
          </div>

          <div className="pt-5">
            <Button variant="outline" size="md" onClick={() => setIsQueueModalOpen(true)}>
              <Plus className="h-4 w-4 mr-1.5" /> Launch Queue
            </Button>
          </div>
        </div>
      </div>

      {actionError && (
        <div className="p-4 bg-red-50 text-red-700 text-sm rounded-xl border border-red-200 flex items-center justify-between">
          <div className="flex items-center space-x-2">
            <AlertTriangle className="h-5 w-5 flex-shrink-0" />
            <span>{actionError}</span>
          </div>
          <button onClick={() => setActionError(null)} className="text-xs font-semibold hover:underline">
            Dismiss
          </button>
        </div>
      )}

      {/* Main Operations Split */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* LEFT: Desk Action Center */}
        <div className="lg:col-span-1 space-y-6">
          <Card
            title="Desk Current Session"
            subtitle={`Counter ${counters.find((c) => c.id === selectedCounterId)?.counter_number || ''}`}
          >
            {counterActiveTicket ? (
              <div className="bg-slate-50 border border-slate-200 rounded-xl p-6 text-center space-y-4">
                <div className="flex justify-center">
                  <Badge variant={counterActiveTicket.status === 'serving' ? 'info' : 'warning'}>
                    {counterActiveTicket.status.toUpperCase()}
                  </Badge>
                </div>

                <div>
                  <h2 className="text-5xl font-black text-slate-900 tracking-wider">
                    {counterActiveTicket.ticket_number}
                  </h2>
                  <p className="text-sm font-semibold text-slate-700 mt-1">
                    {counterActiveTicket.customer_name || 'Patient'}
                  </p>
                  <p className="text-xs text-slate-400 mt-0.5">
                    Service: {counterActiveTicket.service_name || 'General Consultation'}
                  </p>
                </div>

                <div className="pt-2 text-xs text-slate-500 flex items-center justify-center space-x-1">
                  <Clock className="h-3.5 w-3.5" />
                  <span>
                    Called:{' '}
                    {counterActiveTicket.called_at
                      ? new Date(counterActiveTicket.called_at).toLocaleTimeString([], {
                          hour: '2-digit',
                          minute: '2-digit',
                        })
                      : 'Just now'}
                  </span>
                </div>

                {/* State Machine Transition Actions */}
                <div className="grid grid-cols-2 gap-2 pt-2">
                  {counterActiveTicket.status === 'called' ? (
                    <Button
                      variant="primary"
                      className="w-full col-span-2 py-2.5"
                      disabled={startServingMutation.isPending}
                      onClick={() => startServingMutation.mutate(counterActiveTicket.id)}
                    >
                      <Play className="h-4 w-4 mr-2" /> Start Serving
                    </Button>
                  ) : (
                    <Button
                      variant="secondary"
                      className="w-full col-span-2 py-2.5 bg-emerald-600 hover:bg-emerald-700"
                      disabled={completeMutation.isPending}
                      onClick={() => completeMutation.mutate(counterActiveTicket.id)}
                    >
                      <Check className="h-4 w-4 mr-2" /> Complete Service
                    </Button>
                  )}

                  <Button
                    variant="outline"
                    size="sm"
                    disabled={skipMutation.isPending}
                    onClick={() => skipMutation.mutate(counterActiveTicket.id)}
                  >
                    Skip
                  </Button>
                  <Button
                    variant="danger"
                    size="sm"
                    disabled={noShowMutation.isPending}
                    onClick={() => noShowMutation.mutate(counterActiveTicket.id)}
                  >
                    Mark No-Show
                  </Button>
                </div>
              </div>
            ) : (
              <div className="bg-slate-50 border border-dashed border-slate-300 rounded-xl p-8 text-center space-y-4">
                <div className="w-12 h-12 bg-slate-200 text-slate-500 rounded-full flex items-center justify-center mx-auto">
                  <Layers className="h-6 w-6" />
                </div>
                <div>
                  <h4 className="text-sm font-semibold text-slate-800">Counter Desk Idle</h4>
                  <p className="text-xs text-slate-500 mt-1 max-w-xs mx-auto">
                    Click &quot;Call Next Patient&quot; to atomically claim the next waiting ticket from the queue.
                  </p>
                </div>
                <Button
                  variant="primary"
                  className="w-full py-3 text-base shadow-md"
                  disabled={callNextMutation.isPending || waitingTickets.length === 0}
                  onClick={() => callNextMutation.mutate()}
                >
                  <Bell className="h-5 w-5 mr-2" />
                  {callNextMutation.isPending ? 'Calling...' : 'Call Next Patient'}
                </Button>
              </div>
            )}
          </Card>

          {/* Quick Counter Info */}
          <div className="p-4 bg-sky-50/60 rounded-xl border border-sky-100 text-xs text-sky-800 space-y-2">
            <p className="font-semibold flex items-center">
              <span className="w-2 h-2 rounded-full bg-sky-600 mr-2" />
              Concurrency Lock Active
            </p>
            <p className="text-sky-700 leading-relaxed">
              Ticket assignments utilize PostgreSQL <code className="bg-sky-100 px-1 py-0.5 rounded">FOR UPDATE SKIP LOCKED</code>{' '}
              to prevent two counter staff from ever claiming the same patient.
            </p>
          </div>
        </div>

        {/* RIGHT: Waiting Patients Queue Table */}
        <div className="lg:col-span-2">
          <Card
            title={`Waiting Queue (${waitingTickets.length})`}
            subtitle="Real-time chronological queue of patients waiting for consultation"
            action={
              <div className="flex items-center space-x-2">
                <div className="relative w-48">
                  <Search className="h-4 w-4 absolute left-2.5 top-2.5 text-slate-400" />
                  <input
                    type="text"
                    value={searchFilter}
                    onChange={(e) => setSearchFilter(e.target.value)}
                    placeholder="Search ticket..."
                    className="w-full pl-8 pr-3 py-1.5 border border-slate-300 rounded-lg text-xs focus:ring-2 focus:ring-sky-500 focus:outline-none"
                  />
                </div>
                <button
                  onClick={() => refetch()}
                  className="p-1.5 border border-slate-300 rounded-lg text-slate-500 hover:bg-slate-50"
                  title="Refresh Queue"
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
                    <th className="px-4 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                      Position
                    </th>
                    <th className="px-4 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                      Ticket
                    </th>
                    <th className="px-4 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                      Patient
                    </th>
                    <th className="px-4 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                      Service
                    </th>
                    <th className="px-4 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                      Wait Time
                    </th>
                    <th className="px-4 py-3 text-right font-semibold text-slate-600 text-xs uppercase tracking-wider">
                      Action
                    </th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-200 bg-white">
                  {isLoading ? (
                    <tr>
                      <td colSpan={6} className="px-4 py-8 text-center text-slate-400">
                        Loading waiting queue...
                      </td>
                    </tr>
                  ) : filteredWaiting.length === 0 ? (
                    <tr>
                      <td colSpan={6} className="px-4 py-12 text-center text-slate-400">
                        No patients currently waiting in this queue.
                      </td>
                    </tr>
                  ) : (
                    filteredWaiting.map((ticket, index) => (
                      <tr key={ticket.id} className="hover:bg-slate-50/80 transition-colors">
                        <td className="px-4 py-3.5 whitespace-nowrap font-bold text-slate-500">
                          #{index + 1}
                        </td>
                        <td className="px-4 py-3.5 whitespace-nowrap">
                          <span className="font-mono font-bold text-sky-700 bg-sky-50 px-2 py-1 rounded">
                            {ticket.ticket_number}
                          </span>
                        </td>
                        <td className="px-4 py-3.5 whitespace-nowrap font-medium text-slate-800">
                          {ticket.customer_name || 'Patient'}
                        </td>
                        <td className="px-4 py-3.5 whitespace-nowrap text-slate-600">
                          {ticket.service_name || 'General Consultation'}
                        </td>
                        <td className="px-4 py-3.5 whitespace-nowrap text-slate-500 text-xs">
                          ~{ticket.estimated_wait_minutes} min
                        </td>
                        <td className="px-4 py-3.5 whitespace-nowrap text-right">
                          <Button
                            size="sm"
                            variant="outline"
                            onClick={() => api.cancelTicket(ticket.id, 'Cancelled by counter desk')}
                          >
                            Cancel
                          </Button>
                        </td>
                      </tr>
                    ))
                  )}
                </tbody>
              </table>
            </div>
          </Card>
        </div>
      </div>

      {/* Launch Queue Modal */}
      <QueueConfigModal
        isOpen={isQueueModalOpen}
        departments={departments}
        services={services}
        onClose={() => setIsQueueModalOpen(false)}
        onSuccess={() => {
          queryClient.invalidateQueries({ queryKey: ['queues'] });
          refetch();
        }}
      />
    </div>
  );
};
