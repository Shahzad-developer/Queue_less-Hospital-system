import React from 'react';
import { NavLink, useNavigate } from 'react-router-dom';
import {
  ShieldAlert,
  Building,
  CheckCircle,
  Users,
  ShieldCheck,
  BarChart,
  MapPin,
  Bell,
  FileText,
  Settings,
  LogOut,
  LayoutGrid,
} from 'lucide-react';
import { adminApi } from '../services/adminApi';

const navigation = [
  { name: 'Overview', href: '/', icon: LayoutGrid },
  { name: 'Hospitals', href: '/organizations', icon: Building },
  { name: 'Verification Requests', href: '/verifications', icon: CheckCircle },
  { name: 'Users', href: '/users', icon: Users },
  { name: 'Administrators', href: '/administrators', icon: ShieldCheck },
  { name: 'Analytics', href: '/analytics', icon: BarChart },
  { name: 'Hospital Map', href: '/hospital-map', icon: MapPin },
  { name: 'Notifications', href: '/notifications', icon: Bell },
  { name: 'Audit Logs', href: '/audit-logs', icon: FileText },
  { name: 'Platform Settings', href: '/settings', icon: Settings },
];

export const AdminSidebar: React.FC = () => {
  const navigate = useNavigate();

  const handleLogout = async () => {
    await adminApi.signOut();
    navigate('/login');
  };

  return (
    <aside className="w-64 bg-slate-900 border-r border-slate-800 flex flex-col h-screen fixed left-0 top-0 z-30">
      <div className="h-16 flex items-center px-6 border-b border-slate-800">
        <div className="flex items-center space-x-3">
          <div className="bg-red-500/20 text-red-400 p-2 rounded-xl border border-red-500/30">
            <ShieldAlert className="h-5 w-5" />
          </div>
          <div>
            <span className="font-bold text-lg text-slate-100 block leading-tight">QueueLess</span>
            <span className="text-xs text-red-400 font-semibold uppercase tracking-wider">SuperAdmin</span>
          </div>
        </div>
      </div>

      <nav className="flex-1 px-4 py-4 space-y-1 overflow-y-auto">
        {navigation.map((item) => (
          <NavLink
            key={item.name}
            to={item.href}
            end={item.href === '/'}
            className={({ isActive }) =>
              `flex items-center px-3 py-2.5 text-sm font-medium rounded-lg transition-colors ${
                isActive
                  ? 'bg-slate-800 text-sky-400 border border-slate-700/50'
                  : 'text-slate-400 hover:bg-slate-800/50 hover:text-slate-200'
              }`
            }
          >
            <item.icon className="h-4 w-4 mr-3 flex-shrink-0" />
            {item.name}
          </NavLink>
        ))}
      </nav>

      <div className="p-4 border-t border-slate-800">
        <div className="flex items-center justify-between text-xs text-slate-500">
          <span>Root Tenant Privileged</span>
          <button
            type="button"
            onClick={handleLogout}
            className="text-red-400 hover:text-red-300 flex items-center"
          >
            <LogOut className="h-4 w-4 mr-1" /> Logout
          </button>
        </div>
      </div>
    </aside>
  );
};
