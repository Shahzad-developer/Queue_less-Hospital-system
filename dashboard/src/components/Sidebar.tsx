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
  UserCheck,
  FileText,
  Bell,
} from 'lucide-react';
import { BusinessRole } from '../types';

interface NavItem {
  name: string;
  href: string;
  icon: React.ComponentType<{ className?: string }>;
  allowedRoles?: BusinessRole[];
}

const navigation: NavItem[] = [
  { name: 'Overview', href: '/', icon: LayoutDashboard, allowedRoles: ['owner', 'manager', 'staff'] },
  { name: 'Queue Operations', href: '/queues', icon: Activity, allowedRoles: ['owner', 'manager', 'staff'] },
  { name: 'Patient Records', href: '/patients', icon: UserCheck, allowedRoles: ['owner', 'manager', 'staff'] },
  { name: 'Departments', href: '/departments', icon: Building2, allowedRoles: ['owner', 'manager'] },
  { name: 'Services', href: '/services', icon: Stethoscope, allowedRoles: ['owner', 'manager'] },
  { name: 'Counters', href: '/counters', icon: Layers, allowedRoles: ['owner', 'manager'] },
  { name: 'Staff & Roles', href: '/staff', icon: Users, allowedRoles: ['owner', 'manager'] },
  { name: 'Analytics', href: '/analytics', icon: BarChart3, allowedRoles: ['owner', 'manager'] },
  { name: 'Notifications', href: '/notifications', icon: Bell, allowedRoles: ['owner', 'manager', 'staff'] },
  { name: 'Audit Trail', href: '/audit-logs', icon: FileText, allowedRoles: ['owner'] },
  { name: 'Hospital Settings', href: '/settings', icon: Settings, allowedRoles: ['owner'] },
];

export const Sidebar: React.FC<{ userRole?: BusinessRole }> = ({ userRole = 'owner' }) => {
  const filteredNav = navigation.filter((item) => 
    !item.allowedRoles || item.allowedRoles.includes(userRole)
  );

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
      <nav className="flex-1 px-4 py-4 space-y-1 overflow-y-auto">
        {filteredNav.map((item) => (
          <NavLink
            key={item.name}
            to={item.href}
            end={item.href === '/'}
            className={({ isActive }) =>
              `flex items-center px-3 py-2 text-sm font-medium rounded-lg transition-colors ${
                isActive
                  ? 'bg-sky-50 text-sky-700 font-semibold'
                  : 'text-slate-600 hover:bg-slate-50 hover:text-slate-900'
              }`
            }
          >
            <item.icon className="h-4 w-4 mr-3 flex-shrink-0" />
            {item.name}
          </NavLink>
        ))}
      </nav>

      {/* Footer Info */}
      <div className="p-4 border-t border-slate-200">
        <div className="flex items-center justify-between text-xs text-slate-500">
          <div className="flex flex-col truncate max-w-[130px]">
            <span className="truncate font-medium text-slate-700">St. Jude Hospital</span>
            <span className="text-[10px] text-sky-600 uppercase font-semibold">{userRole}</span>
          </div>
          <NavLink to="/login" className="text-red-500 hover:text-red-700 flex items-center">
            <LogOut className="h-3.5 w-3.5 mr-1" /> Logout
          </NavLink>
        </div>
      </div>
    </aside>
  );
};
