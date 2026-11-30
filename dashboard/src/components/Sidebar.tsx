import React from 'react';
import { NavLink } from 'react-router-dom';
import {
  LayoutDashboard,
  Users,
  Building2,
  Stethoscope,
  Layers,
  BarChart3,
  Settings,
  Activity,
  LogOut,
} from 'lucide-react';

const navigation = [
  { name: 'Overview', href: '/', icon: LayoutDashboard },
  { name: 'Queue Management', href: '/queues', icon: Activity },
  { name: 'Departments', href: '/departments', icon: Building2 },
  { name: 'Services', href: '/services', icon: Stethoscope },
  { name: 'Counters', href: '/counters', icon: Layers },
  { name: 'Staff Members', href: '/staff', icon: Users },
  { name: 'Analytics', href: '/analytics', icon: BarChart3 },
  { name: 'Hospital Settings', href: '/settings', icon: Settings },
];

export const Sidebar: React.FC = () => {
  return (
    <aside className="w-64 bg-white border-r border-slate-200 flex flex-col h-screen fixed left-0 top-0 z-30">
      {/* Brand Header */}
      <div className="h-16 flex items-center px-6 border-b border-slate-200">
        <div className="flex items-center space-x-3">
          <div className="bg-sky-600 text-white p-2 rounded-xl">
            <Activity className="h-5 w-5" />
          </div>
          <div>
            <span className="font-bold text-lg text-slate-900 block leading-tight">QueueLess</span>
            <span className="text-xs text-slate-500 font-medium">Business Portal</span>
          </div>
        </div>
      </div>

      {/* Navigation Links */}
      <nav className="flex-1 px-4 py-6 space-y-1 overflow-y-auto">
        {navigation.map((item) => (
          <NavLink
            key={item.name}
            to={item.href}
            end={item.href === '/'}
            className={({ isActive }) =>
              `flex items-center px-3 py-2.5 text-sm font-medium rounded-lg transition-colors ${
                isActive
                  ? 'bg-sky-50 text-sky-700'
                  : 'text-slate-600 hover:bg-slate-50 hover:text-slate-900'
              }`
            }
          >
            <item.icon className="h-5 w-5 mr-3 flex-shrink-0" />
            {item.name}
          </NavLink>
        ))}
      </nav>

      {/* Footer Info */}
      <div className="p-4 border-t border-slate-200">
        <div className="flex items-center justify-between text-xs text-slate-500">
          <span>St. Jude General Hospital</span>
          <NavLink to="/login" className="text-red-500 hover:text-red-700 flex items-center">
            <LogOut className="h-4 w-4 mr-1" /> Logout
          </NavLink>
        </div>
      </div>
    </aside>
  );
};
