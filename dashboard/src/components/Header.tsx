import React from 'react';
import { Bell, User, Hospital } from 'lucide-react';

export const Header: React.FC = () => {
  return (
    <header className="h-16 bg-white border-b border-slate-200 flex items-center justify-between px-8 sticky top-0 z-20">
      <div className="flex items-center space-x-3">
        <div className="flex items-center space-x-2 text-slate-700 text-sm font-medium">
          <Hospital className="h-4 w-4 text-sky-600" />
          <span>General Outpatient Department</span>
        </div>
        <span className="inline-flex items-center px-2 py-0.5 rounded text-xs font-medium bg-emerald-100 text-emerald-800">
          Queue Active
        </span>
      </div>

      <div className="flex items-center space-x-4">
        <button
          type="button"
          className="p-2 text-slate-500 hover:text-slate-700 hover:bg-slate-100 rounded-lg relative"
        >
          <Bell className="h-5 w-5" />
          <span className="absolute top-1.5 right-1.5 w-2 h-2 bg-sky-600 rounded-full"></span>
        </button>

        <div className="flex items-center space-x-3 border-l border-slate-200 pl-4">
          <div className="w-8 h-8 rounded-full bg-sky-100 text-sky-800 flex items-center justify-center font-semibold text-sm">
            <User className="h-4 w-4" />
          </div>
          <div className="text-left">
            <p className="text-sm font-medium text-slate-900 leading-tight">Dr. Sarah Jenkins</p>
            <p className="text-xs text-slate-500">Chief Hospital Manager</p>
          </div>
        </div>
      </div>
    </header>
  );
};
