import React from 'react';
import { useQuery } from '@tanstack/react-query';
import { Card } from '../components/Card';
import { api, CURRENT_BUSINESS_ID } from '../services/api';
import {
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
  PieChart,
  Pie,
  Cell,
  Legend,
} from 'recharts';

const DEPT_COLORS = ['#0284C7', '#10B981', '#F59E0B', '#8B5CF6', '#EC4899'];

export const AnalyticsPage: React.FC = () => {
  const { data: stats, isLoading: statsLoading } = useQuery({
    queryKey: ['queue-statistics', CURRENT_BUSINESS_ID],
    queryFn: () => api.getQueueStatistics(CURRENT_BUSINESS_ID),
  });

  const { data: breakdown, isLoading: breakdownLoading } = useQuery({
    queryKey: ['hospital-analytics-breakdown', CURRENT_BUSINESS_ID],
    queryFn: () => api.getHospitalAnalyticsBreakdown(CURRENT_BUSINESS_ID, 7),
  });

  const dailyVolume = breakdown?.daily_volume ?? [];
  const deptBreakdown = breakdown?.department_breakdown ?? [];

  const totalToday = stats?.total_tickets_today ?? 0;
  const completedToday = stats?.completed_tickets ?? 0;
  const cancelledToday = stats?.cancelled_tickets ?? 0;
  const completionRate = totalToday > 0 ? ((completedToday / totalToday) * 100).toFixed(1) : '0.0';
  const cancelRate = totalToday > 0 ? ((cancelledToday / totalToday) * 100).toFixed(1) : '0.0';

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Hospital Queue Analytics</h1>
        <p className="text-slate-500 text-sm mt-0.5">
          Real-time patient volume metrics and department distribution from PostgreSQL.
        </p>
      </div>

      {/* Top 3 Analytical Summary Cards */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-5">
        <Card>
          <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Today&apos;s Completion Rate</p>
          <h3 className="text-3xl font-bold text-slate-900 mt-1">
            {statsLoading ? '...' : `${completionRate}%`}
          </h3>
          <p className="text-xs text-emerald-600 mt-1 font-medium">
            {completedToday} completed / {totalToday} queued today
          </p>
        </Card>
        <Card>
          <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Average Wait Time</p>
          <h3 className="text-3xl font-bold text-slate-900 mt-1">
            {statsLoading ? '...' : `${stats?.average_wait_minutes ?? 0} min`}
          </h3>
          <p className="text-xs text-slate-500 mt-1 font-medium">
            Avg service duration: {stats?.average_service_minutes ?? 0} min
          </p>
        </Card>
        <Card>
          <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Cancellation Rate</p>
          <h3 className="text-3xl font-bold text-slate-900 mt-1">
            {statsLoading ? '...' : `${cancelRate}%`}
          </h3>
          <p className="text-xs text-slate-400 mt-1">{cancelledToday} cancelled tickets today</p>
        </Card>
      </div>

      {/* Primary Chart: Weekly Patient Volume & Completion */}
      <Card title="7-Day Patient Volume & Outcomes" subtitle="Total queues registered vs completed consultations">
        {breakdownLoading ? (
          <div className="h-64 flex items-center justify-center text-sm text-slate-400">Loading analytics...</div>
        ) : dailyVolume.length === 0 ? (
          <div className="h-64 flex flex-col items-center justify-center text-center text-slate-500 text-sm">
            <p className="font-medium text-slate-700">No ticket volume data recorded yet</p>
            <p className="text-xs text-slate-400 mt-1">
              Charts populate automatically once patients join active hospital queues.
            </p>
          </div>
        ) : (
          <div className="h-80 w-full mt-4">
            <ResponsiveContainer width="100%" height="100%">
              <BarChart data={dailyVolume}>
                <CartesianGrid strokeDasharray="3 3" vertical={false} stroke="#E2E8F0" />
                <XAxis dataKey="day" stroke="#64748B" fontSize={12} />
                <YAxis stroke="#64748B" fontSize={12} />
                <Tooltip />
                <Legend />
                <Bar dataKey="completed" fill="#16A34A" name="Completed Consultations" radius={[4, 4, 0, 0]} />
                <Bar dataKey="cancelled" fill="#EF4444" name="Cancelled / No-Show" radius={[4, 4, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </div>
        )}
      </Card>

      {/* Department Breakdown */}
      <Card title="Patient Volume by Clinical Department" subtitle="Distribution across active hospital units (last 7 days)">
        {breakdownLoading ? (
          <div className="h-64 flex items-center justify-center text-sm text-slate-400">Loading breakdown...</div>
        ) : deptBreakdown.length === 0 ? (
          <div className="h-64 flex flex-col items-center justify-center text-center text-slate-500 text-sm">
            <p className="font-medium text-slate-700">No department ticket distribution available</p>
            <p className="text-xs text-slate-400 mt-1">No tickets have been recorded in the last 7 days.</p>
          </div>
        ) : (
          <div className="h-72 w-full mt-4">
            <ResponsiveContainer width="100%" height="100%">
              <PieChart>
                <Pie data={deptBreakdown} dataKey="value" nameKey="name" cx="50%" cy="50%" outerRadius={90} label>
                  {deptBreakdown.map((entry, idx) => (
                    <Cell key={entry.name} fill={DEPT_COLORS[idx % DEPT_COLORS.length]} />
                  ))}
                </Pie>
                <Tooltip />
                <Legend />
              </PieChart>
            </ResponsiveContainer>
          </div>
        )}
      </Card>
    </div>
  );
};
