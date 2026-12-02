import React, { useEffect } from 'react';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { Link } from 'react-router-dom';
import { ShieldCheck, Bell } from 'lucide-react';
import { adminApi } from '../services/adminApi';
import { supabase } from '../services/supabase';

export const AdminHeader: React.FC = () => {
  const queryClient = useQueryClient();

  const { data: notifications = [] } = useQuery({
    queryKey: ['admin-notifications'],
    queryFn: () => adminApi.getPlatformNotifications(),
  });

  useEffect(() => {
    const channel = supabase
      .channel('admin-realtime-notifications')
      .on(
        'postgres_changes',
        { event: '*', schema: 'public', table: 'notifications' },
        () => {
          queryClient.invalidateQueries({ queryKey: ['admin-notifications'] });
        }
      )
      .subscribe();

    return () => {
      supabase.removeChannel(channel);
    };
  }, [queryClient]);

  const unreadCount = notifications.filter((n) => !n.is_read).length;

  return (
    <header className="h-16 bg-slate-900 border-b border-slate-800 flex items-center justify-between px-8 sticky top-0 z-20">
      <div className="flex items-center space-x-2">
        <span className="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-red-950/60 text-red-300 border border-red-800">
          Root Administrator Mode
        </span>
      </div>

      <div className="flex items-center space-x-4">
        <Link
          to="/notifications"
          className="p-2 text-slate-400 hover:text-slate-200 hover:bg-slate-800 rounded-lg relative"
          title="Platform Notification Center"
        >
          <Bell className="h-5 w-5" />
          {unreadCount > 0 && (
            <span className="absolute -top-0.5 -right-0.5 min-w-[18px] h-[18px] px-1 bg-red-600 text-white text-[10px] font-bold rounded-full flex items-center justify-center">
              {unreadCount > 9 ? '9+' : unreadCount}
            </span>
          )}
        </Link>

        <div className="flex items-center space-x-3 border-l border-slate-800 pl-4">
          <div className="w-8 h-8 rounded-full bg-slate-800 text-sky-400 flex items-center justify-center font-semibold text-sm border border-slate-700">
            <ShieldCheck className="h-4 w-4" />
          </div>
          <div className="text-left">
            <p className="text-sm font-medium text-slate-200 leading-tight">Platform SuperAdmin</p>
            <p className="text-xs text-slate-400">Server-Verified Session</p>
          </div>
        </div>
      </div>
    </header>
  );
};
