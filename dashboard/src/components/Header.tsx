import React, { useState, useRef, useEffect } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { Link } from 'react-router-dom';
import { Bell, User, Hospital, CheckCheck, AlertTriangle, Activity } from 'lucide-react';
import { api, CURRENT_BUSINESS_ID } from '../services/api';
import { useRealtimeNotifications } from '../hooks/useRealtimeNotifications';

export const Header: React.FC = () => {
  const [dropdownOpen, setDropdownOpen] = useState(false);
  const dropdownRef = useRef<HTMLDivElement>(null);
  const queryClient = useQueryClient();

  useRealtimeNotifications(CURRENT_BUSINESS_ID);

  const { data: notifications = [] } = useQuery({
    queryKey: ['dashboard-notifications', CURRENT_BUSINESS_ID],
    queryFn: () => api.getNotifications(CURRENT_BUSINESS_ID),
  });

  const markAllMutation = useMutation({
    mutationFn: () => api.markAllNotificationsRead(),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['dashboard-notifications'] });
    },
  });

  const unreadCount = notifications.filter((n) => !n.is_read).length;

  useEffect(() => {
    const handleClickOutside = (event: MouseEvent) => {
      if (dropdownRef.current && !dropdownRef.current.contains(event.target as Node)) {
        setDropdownOpen(false);
      }
    };
    document.addEventListener('mousedown', handleClickOutside);
    return () => document.removeEventListener('mousedown', handleClickOutside);
  }, []);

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
        {/* Notification Bell & Dropdown */}
        <div className="relative" ref={dropdownRef}>
          <button
            type="button"
            onClick={() => setDropdownOpen((prev) => !prev)}
            aria-label="Open notifications"
            className="p-2 text-slate-500 hover:text-slate-700 hover:bg-slate-100 rounded-lg relative"
          >
            <Bell className="h-5 w-5" />
            {unreadCount > 0 && (
              <span className="absolute -top-0.5 -right-0.5 min-w-[18px] h-[18px] px-1 bg-red-600 text-white text-[10px] font-bold rounded-full flex items-center justify-center">
                {unreadCount > 9 ? '9+' : unreadCount}
              </span>
            )}
          </button>

          {dropdownOpen && (
            <div className="absolute right-0 mt-2 w-80 sm:w-96 bg-white rounded-xl shadow-lg border border-slate-200 overflow-hidden z-50">
              <div className="px-4 py-3 border-b border-slate-100 flex items-center justify-between bg-slate-50">
                <span className="text-sm font-semibold text-slate-900">
                  Notifications {unreadCount > 0 ? `(${unreadCount})` : ''}
                </span>
                {unreadCount > 0 && (
                  <button
                    type="button"
                    onClick={() => markAllMutation.mutate()}
                    className="text-xs text-sky-600 hover:text-sky-800 font-medium flex items-center"
                  >
                    <CheckCheck className="h-3.5 w-3.5 mr-1" />
                    Mark all read
                  </button>
                )}
              </div>

              <div className="max-h-80 overflow-y-auto divide-y divide-slate-100">
                {notifications.length === 0 ? (
                  <div className="p-6 text-center text-xs text-slate-500">
                    No operational notifications yet.
                  </div>
                ) : (
                  notifications.slice(0, 6).map((item) => (
                    <div
                      key={item.id}
                      className={`px-4 py-3 flex items-start space-x-3 ${
                        item.is_read ? 'bg-white' : 'bg-sky-50/40'
                      }`}
                    >
                      <div className="mt-0.5">
                        {item.priority === 'high' || item.priority === 'urgent' ? (
                          <AlertTriangle className="h-4 w-4 text-amber-600" />
                        ) : (
                          <Activity className="h-4 w-4 text-sky-600" />
                        )}
                      </div>
                      <div className="flex-1 min-w-0">
                        <p className="text-xs font-semibold text-slate-900 truncate">{item.title}</p>
                        <p className="text-xs text-slate-600 line-clamp-2 mt-0.5">{item.body}</p>
                        <p className="text-[10px] text-slate-400 mt-1">
                          {new Date(item.created_at).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                        </p>
                      </div>
                    </div>
                  ))
                )}
              </div>

              <div className="px-4 py-2.5 border-t border-slate-100 bg-slate-50 text-center">
                <Link
                  to="/notifications"
                  onClick={() => setDropdownOpen(false)}
                  className="text-xs font-semibold text-sky-600 hover:text-sky-800"
                >
                  View All Notifications
                </Link>
              </div>
            </div>
          )}
        </div>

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
