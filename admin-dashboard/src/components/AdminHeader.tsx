import React from 'react';
import { ShieldCheck, Bell } from 'lucide-react';

export const AdminHeader: React.FC = () => {
  return (
    <header className="h-16 bg-slate-900 border-b border-slate-800 flex items-center justify-between px-8 sticky top-0 z-20">
      <div className="flex items-center space-x-2">
        <span className="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-red-950/60 text-red-300 border border-red-800">
          Root Administrator Mode
        </span>
      </div>

      <div className="flex items-center space-x-4">
        <button
          type="button"
          className="p-2 text-slate-400 hover:text-slate-200 hover:bg-slate-800 rounded-lg relative"
        >
          <Bell className="h-5 w-5" />
          <span className="absolute top-1.5 right-1.5 w-2 h-2 bg-red-500 rounded-full"></span>
        </button>

        <div className="flex items-center space-x-3 border-l border-slate-800 pl-4">
          <div className="w-8 h-8 rounded-full bg-slate-800 text-sky-400 flex items-center justify-center font-semibold text-sm border border-slate-700">
            <ShieldCheck className="h-4 w-4" />
          </div>
          <div className="text-left">
            <p className="text-sm font-medium text-slate-200 leading-tight">Master Operator</p>
            <p className="text-xs text-slate-400">Security Clearance Level 5</p>
          </div>
        </div>
      </div>
    </header>
  );
};
