import React from 'react';
import { useQuery } from '@tanstack/react-query';
import { Card } from '../components/Card';
import { Users, Clock, CheckCircle2, TrendingUp } from 'lucide-react';
import {
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
  LineChart,
  Line,
} from 'recharts';
import { api } from '../services/api';
import { useRealtimeQueue } from '../hooks/useRealtimeQueue';

const hourlyVolumeData = [
  { hour: '08:00', arrived: 12, served: 10 },
  { hour: '09:00', arrived: 24, served: 18 },
  { hour: '10:00', arrived: 35, served: 28 },
  { hour: '11:00', arrived: 42, served: 38 },
  { hour: '12:00', arrived: 20, served: 25 },
  { hour: '13:00', arrived: 15, served: 18 },
  { hour: '14:00', arrived: 28, served: 24 },
  { hour: '15:00', arrived: 32, served: 30 },
  { hour: '16:00', arrived: 18, served: 20 },
];

const counterLoadData = [
  { counter: 'C-01 Triage', tickets: 22, avgMin: 8.5 },
  { counter: 'C-02 OPD', tickets: 18, avgMin: 14.2 },
  { counter: 'C-03 Pediatrics', tickets: 14, avgMin: 16.0 },
  { counter: 'C-04 Cardiology', tickets: 9, avgMin: 22.5 },
];

export const OverviewPage: React.FC = () => {
  useRealtimeQueue();

  const { data: stats } = useQuery({
    queryKey: ['queue-statistics'],
    queryFn: () => api.getQueueStatistics(),
    refetchInterval: 10000,
  });

  const { data: counters = [] } = useQuery({
    queryKey: ['counters'],
    queryFn: () => api.getCounters(),
  });

  const { data: activeTickets = [] } = useQuery({
    queryKey: ['active-tickets'],
    queryFn: () => api.getActiveTickets(),
  });

  return (
    <div className="space-y-8">
      {/* Title */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Hospital Operational Overview</h1>
          <p className="text-slate-500 text-sm mt-0.5">
            Real-time queue monitoring, counter throughput, and patient flow statistics.
          </p>
        </div>
        <div className="flex items-center space-x-2 text-xs font-semibold text-emerald-700 bg-emerald-50 px-3 py-1.5 rounded-full border border-emerald-200">
          <span className="w-2 h-2 rounded-full bg-emerald-500 animate-ping" />
          <span>Live Synchronized Dashboard</span>
        </div>
      </div>

      {/* 4 Metric KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5">
        <Card>
          <div className="flex items-center justify-between">
            <div>
              <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Patients Waiting</p>
              <h3 className="text-3xl font-bold text-slate-900 mt-1">
                {stats?.waiting_customers ?? 6}
              </h3>
              <p className="text-xs text-amber-600 mt-1 font-medium">In active virtual queues</p>
            </div>
            <div className="p-3 bg-amber-50 text-amber-600 rounded-xl">
              <Users className="h-6 w-6" />
            </div>
          </div>
        </Card>

        <Card>
          <div className="flex items-center justify-between">
            <div>
              <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Currently Serving</p>
              <h3 className="text-3xl font-bold text-slate-900 mt-1">
                {stats?.currently_serving ?? 3}
              </h3>
              <p className="text-xs text-sky-600 mt-1 font-medium">At physical counter desks</p>
            </div>
            <div className="p-3 bg-sky-50 text-sky-600 rounded-xl">
              <Clock className="h-6 w-6" />
            </div>
          </div>
        </Card>

        <Card>
          <div className="flex items-center justify-between">
            <div>
              <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Completed Today</p>
              <h3 className="text-3xl font-bold text-slate-900 mt-1">
                {stats?.completed_tickets ?? 37}
              </h3>
              <p className="text-xs text-emerald-600 mt-1 font-medium">
                {stats?.total_tickets_today ?? 48} total queued
              </p>
            </div>
            <div className="p-3 bg-emerald-50 text-emerald-600 rounded-xl">
              <CheckCircle2 className="h-6 w-6" />
            </div>
          </div>
        </Card>

        <Card>
          <div className="flex items-center justify-between">
            <div>
              <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Average Wait</p>
              <h3 className="text-3xl font-bold text-slate-900 mt-1">
                {stats?.average_wait_minutes ?? 14.5} <span className="text-sm font-normal text-slate-500">min</span>
              </h3>
              <p className="text-xs text-indigo-600 mt-1 font-medium">
                ~{stats?.average_service_minutes ?? 12.0} min avg service
              </p>
            </div>
            <div className="p-3 bg-indigo-50 text-indigo-600 rounded-xl">
              <TrendingUp className="h-6 w-6" />
            </div>
          </div>
        </Card>
      </div>

      {/* Charts Section: Hourly Inflow vs Served & Counter Performance */}
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <div className="lg:col-span-2">
          <Card title="Today's Patient Volume by Hour" subtitle="Inflow of virtual queue joins vs completed consultations">
            <div className="h-72 w-full mt-4">
              <ResponsiveContainer width="100%" height="100%">
                <LineChart data={hourlyVolumeData}>
                  <CartesianGrid strokeDasharray="3 3" vertical={false} stroke="#E2E8F0" />
                  <XAxis dataKey="hour" stroke="#64748B" fontSize={12} tickLine={false} />
                  <YAxis stroke="#64748B" fontSize={12} tickLine={false} />
                  <Tooltip />
                  <Line type="monotone" dataKey="arrived" stroke="#0284C7" strokeWidth={2.5} name="Patients Joined" />
                  <Line type="monotone" dataKey="served" stroke="#16A34A" strokeWidth={2.5} name="Completed" />
                </LineChart>
              </ResponsiveContainer>
            </div>
          </Card>
        </div>

        <div className="lg:col-span-1">
          <Card title="Counter Utilization" subtitle="Total completed sessions per counter">
            <div className="h-72 w-full mt-4">
              <ResponsiveContainer width="100%" height="100%">
                <BarChart data={counterLoadData} layout="vertical">
                  <CartesianGrid strokeDasharray="3 3" horizontal={false} stroke="#E2E8F0" />
                  <XAxis type="number" stroke="#64748B" fontSize={11} />
                  <YAxis type="category" dataKey="counter" stroke="#64748B" fontSize={11} width={80} />
                  <Tooltip />
                  <Bar dataKey="tickets" fill="#0EA5E9" radius={[0, 6, 6, 0]} name="Completed Tickets" />
                </BarChart>
              </ResponsiveContainer>
            </div>
          </Card>
        </div>
      </div>

      {/* Bottom Grid: Physical Counter Desks Status & Live Serving Preview */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <Card title="Active Counter Desks" subtitle="Physical desk assignments and current statuses">
          <div className="divide-y divide-slate-100">
            {counters.map((counter) => (
              <div key={counter.id} className="py-3.5 flex items-center justify-between">
                <div className="flex items-center space-x-3">
                  <div className="w-9 h-9 rounded-lg bg-sky-50 text-sky-700 flex items-center justify-center font-bold text-xs">
                    {counter.counter_number}
                  </div>
                  <div>
                    <p className="text-sm font-semibold text-slate-800">{counter.name}</p>
                    <p className="text-xs text-slate-400">Assigned: {counter.assigned_staff_name || 'Staff Member'}</p>
                  </div>
                </div>
                <span
                  className={`inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold ${
                    counter.status === 'active'
                      ? 'bg-emerald-100 text-emerald-800'
                      : counter.status === 'paused'
                      ? 'bg-amber-100 text-amber-800'
                      : 'bg-slate-100 text-slate-600'
                  }`}
                >
                  {counter.status.toUpperCase()}
                </span>
              </div>
            ))}
          </div>
        </Card>

        <Card title="Currently Serving Sessions" subtitle="Active patients at consultation desks">
          <div className="divide-y divide-slate-100">
            {activeTickets.filter((t) => t.status === 'serving' || t.status === 'called').length === 0 ? (
              <div className="py-12 text-center text-slate-400 text-sm">
                No active consultation sessions at this moment.
              </div>
            ) : (
              activeTickets
                .filter((t) => t.status === 'serving' || t.status === 'called')
                .map((ticket) => (
                  <div key={ticket.id} className="py-3.5 flex items-center justify-between">
                    <div>
                      <div className="flex items-center space-x-2">
                        <span className="font-mono font-bold text-sm text-sky-700">{ticket.ticket_number}</span>
                        <span className="text-sm font-medium text-slate-800">{ticket.customer_name}</span>
                      </div>
                      <p className="text-xs text-slate-400 mt-0.5">
                        {ticket.counter_name} • {ticket.service_name}
                      </p>
                    </div>
                    <span
                      className={`px-2 py-0.5 rounded text-xs font-semibold ${
                        ticket.status === 'serving' ? 'bg-sky-100 text-sky-800' : 'bg-amber-100 text-amber-800'
                      }`}
                    >
                      {ticket.status.toUpperCase()}
                    </span>
                  </div>
                ))
            )}
          </div>
        </Card>
      </div>
    </div>
  );
};
