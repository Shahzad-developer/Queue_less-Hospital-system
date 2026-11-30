import React from 'react';
import { Card } from '../components/Card';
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
  PieChart,
  Pie,
  Cell,
  Legend,
} from 'recharts';

const dailyVolumeTrends = [
  { day: 'Mon', total: 64, completed: 58, cancelled: 4 },
  { day: 'Tue', total: 72, completed: 68, cancelled: 3 },
  { day: 'Wed', total: 85, completed: 79, cancelled: 5 },
  { day: 'Thu', total: 60, completed: 56, cancelled: 2 },
  { day: 'Fri', total: 95, completed: 88, cancelled: 6 },
  { day: 'Sat', total: 45, completed: 42, cancelled: 2 },
  { day: 'Sun', total: 30, completed: 28, cancelled: 1 },
];

const departmentBreakdown = [
  { name: 'Emergency & Triage', value: 42, color: '#0284C7' },
  { name: 'General Outpatient', value: 35, color: '#10B981' },
  { name: 'Pediatrics', value: 15, color: '#F59E0B' },
  { name: 'Cardiology', value: 8, color: '#8B5CF6' },
];

const waitTimeDurations = [
  { time: '08:00', avgWait: 10.2 },
  { time: '09:00', avgWait: 14.5 },
  { time: '10:00', avgWait: 22.0 },
  { time: '11:00', avgWait: 26.5 },
  { time: '12:00', avgWait: 18.0 },
  { time: '13:00', avgWait: 12.0 },
  { time: '14:00', avgWait: 15.5 },
  { time: '15:00', avgWait: 19.0 },
  { time: '16:00', avgWait: 11.0 },
];

export const AnalyticsPage: React.FC = () => {
  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-900">Hospital Queue Analytics</h1>
        <p className="text-slate-500 text-sm mt-0.5">
          Comprehensive patient volume metrics, wait time trends, and counter performance data.
        </p>
      </div>

      {/* Top 3 Analytical Summary Cards */}
      <div className="grid grid-cols-1 md:grid-cols-3 gap-5">
        <Card>
          <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Weekly Completion Rate</p>
          <h3 className="text-3xl font-bold text-slate-900 mt-1">94.8%</h3>
          <p className="text-xs text-emerald-600 mt-1 font-medium">419 completed / 442 queued</p>
        </Card>
        <Card>
          <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">Peak Wait Time Window</p>
          <h3 className="text-3xl font-bold text-slate-900 mt-1">10:30 - 11:30</h3>
          <p className="text-xs text-amber-600 mt-1 font-medium">Average 26.5 minutes wait</p>
        </Card>
        <Card>
          <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">No-Show & Dropoff Rate</p>
          <h3 className="text-3xl font-bold text-slate-900 mt-1">2.3%</h3>
          <p className="text-xs text-slate-400 mt-1">Significantly below national 12% avg</p>
        </Card>
      </div>

      {/* Primary Chart: Weekly Patient Volume & Completion */}
      <Card title="Weekly Patient Volume & Outcomes" subtitle="Total queues registered vs completed consultations">
        <div className="h-80 w-full mt-4">
          <ResponsiveContainer width="100%" height="100%">
            <BarChart data={dailyVolumeTrends}>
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
      </Card>

      {/* Split Charts: Department Breakdown & Wait Times Throughout the Day */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <Card title="Patient Volume by Clinical Department" subtitle="Percentage distribution across hospital units">
          <div className="h-72 w-full mt-4">
            <ResponsiveContainer width="100%" height="100%">
              <PieChart>
                <Pie
                  data={departmentBreakdown}
                  dataKey="value"
                  nameKey="name"
                  cx="50%"
                  cy="50%"
                  outerRadius={90}
                  innerRadius={50}
                  paddingAngle={4}
                  label
                >
                  {departmentBreakdown.map((entry, index) => (
                    <Cell key={`cell-${index}`} fill={entry.color} />
                  ))}
                </Pie>
                <Tooltip />
                <Legend />
              </PieChart>
            </ResponsiveContainer>
          </div>
        </Card>

        <Card title="Average Waiting Duration Trend (Minutes)" subtitle="Hourly fluctuation of patient waiting times">
          <div className="h-72 w-full mt-4">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={waitTimeDurations}>
                <CartesianGrid strokeDasharray="3 3" vertical={false} stroke="#E2E8F0" />
                <XAxis dataKey="time" stroke="#64748B" fontSize={12} />
                <YAxis stroke="#64748B" fontSize={12} />
                <Tooltip />
                <Line
                  type="monotone"
                  dataKey="avgWait"
                  stroke="#8B5CF6"
                  strokeWidth={3}
                  dot={{ r: 4 }}
                  name="Wait Time (min)"
                />
              </LineChart>
            </ResponsiveContainer>
          </div>
        </Card>
      </div>
    </div>
  );
};
