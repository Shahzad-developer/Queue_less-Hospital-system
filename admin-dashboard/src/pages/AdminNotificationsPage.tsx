import React, { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { Bell, CheckCheck, AlertTriangle } from 'lucide-react';
import { AdminCard } from '../components/AdminCard';
import { adminApi } from '../services/adminApi';

export const AdminNotificationsPage: React.FC = () => {
  const queryClient = useQueryClient();
  const [filter, setFilter] = useState<'all' | 'unread'>('all');

  const { data: notifications = [], isLoading } = useQuery({
    queryKey: ['admin-notifications'],
    queryFn: () => adminApi.getPlatformNotifications(),
  });

  const markReadMutation = useMutation({
    mutationFn: (id: string) => adminApi.markNotificationRead(id),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['admin-notifications'] }),
  });

  const markAllMutation = useMutation({
    mutationFn: () => adminApi.markAllNotificationsRead(),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ['admin-notifications'] }),
  });

  const unreadCount = notifications.filter((n) => !n.is_read).length;
  const displayed = filter === 'unread' ? notifications.filter((n) => !n.is_read) : notifications;

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-100">Platform Notification Center</h1>
          <p className="text-sm text-slate-400 mt-1">
            Real-time verification submissions, security alerts, and platform events.
          </p>
        </div>

        <div className="flex items-center space-x-3">
          <div className="inline-flex rounded-lg bg-slate-900 border border-slate-800 p-1">
            <button
              type="button"
              onClick={() => setFilter('all')}
              className={`px-3 py-1 text-xs font-semibold rounded ${
                filter === 'all' ? 'bg-sky-600 text-white' : 'text-slate-400'
              }`}
            >
              All ({notifications.length})
            </button>
            <button
              type="button"
              onClick={() => setFilter('unread')}
              className={`px-3 py-1 text-xs font-semibold rounded ${
                filter === 'unread' ? 'bg-sky-600 text-white' : 'text-slate-400'
              }`}
            >
              Unread ({unreadCount})
            </button>
          </div>
          <button
            type="button"
            disabled={unreadCount === 0}
            onClick={() => markAllMutation.mutate()}
            className="px-3 py-1.5 rounded-lg bg-slate-800 hover:bg-slate-700 disabled:opacity-40 text-xs font-semibold text-slate-200 flex items-center"
          >
            <CheckCheck className="h-3.5 w-3.5 mr-1.5" /> Mark All Read
          </button>
        </div>
      </div>

      <AdminCard>
        {isLoading ? (
          <p className="text-xs text-slate-400 py-8 text-center">Loading platform notifications...</p>
        ) : displayed.length === 0 ? (
          <div className="py-12 text-center">
            <Bell className="h-10 w-10 text-slate-600 mx-auto mb-2" />
            <p className="text-sm text-slate-400">No platform notifications to display.</p>
          </div>
        ) : (
          <div className="divide-y divide-slate-800">
            {displayed.map((n) => (
              <div
                key={n.id}
                className={`py-3.5 px-2 flex items-start justify-between gap-4 ${
                  n.is_read ? '' : 'bg-slate-800/30 rounded-lg'
                }`}
              >
                <div className="flex items-start space-x-3">
                  <AlertTriangle
                    className={`h-4 w-4 mt-0.5 ${
                      n.priority === 'urgent' || n.priority === 'high' ? 'text-amber-400' : 'text-sky-400'
                    }`}
                  />
                  <div>
                    <p className="text-sm font-semibold text-slate-100">{n.title}</p>
                    <p className="text-xs text-slate-400 mt-0.5">{n.body}</p>
                    <p className="text-[11px] text-slate-500 mt-1">
                      {new Date(n.created_at).toLocaleString()} · {n.notification_type}
                    </p>
                  </div>
                </div>
                {!n.is_read && (
                  <button
                    type="button"
                    onClick={() => markReadMutation.mutate(n.id)}
                    className="text-xs text-sky-400 hover:text-sky-300 whitespace-nowrap"
                  >
                    Mark read
                  </button>
                )}
              </div>
            ))}
          </div>
        )}
      </AdminCard>
    </div>
  );
};
