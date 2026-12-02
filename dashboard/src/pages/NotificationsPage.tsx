import React, { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { Bell, CheckCheck, AlertTriangle, Clock, Activity, CheckCircle2 } from 'lucide-react';
import { Card } from '../components/Card';
import { Button } from '../components/Button';
import { Badge } from '../components/Badge';
import { api, CURRENT_BUSINESS_ID } from '../services/api';
import { useRealtimeNotifications } from '../hooks/useRealtimeNotifications';
import { DashboardNotification } from '../types';

export const NotificationsPage: React.FC = () => {
  const queryClient = useQueryClient();
  const [filter, setFilter] = useState<'all' | 'unread'>('all');

  useRealtimeNotifications(CURRENT_BUSINESS_ID);

  const { data: notifications = [], isLoading } = useQuery({
    queryKey: ['dashboard-notifications', CURRENT_BUSINESS_ID],
    queryFn: () => api.getNotifications(CURRENT_BUSINESS_ID),
  });

  const markReadMutation = useMutation({
    mutationFn: (id: string) => api.markNotificationRead(id),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['dashboard-notifications'] });
    },
  });

  const markAllMutation = useMutation({
    mutationFn: () => api.markAllNotificationsRead(),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['dashboard-notifications'] });
    },
  });

  const unreadCount = notifications.filter((n) => !n.is_read).length;
  const displayed = filter === 'unread' ? notifications.filter((n) => !n.is_read) : notifications;

  const getIcon = (notif: DashboardNotification) => {
    if (notif.notification_type === 'queue_delayed' || notif.priority === 'high' || notif.priority === 'urgent') {
      return <AlertTriangle className="h-5 w-5 text-amber-600" />;
    }
    if (notif.notification_type === 'ticket_created') {
      return <Activity className="h-5 w-5 text-sky-600" />;
    }
    if (notif.notification_type === 'service_completed') {
      return <CheckCircle2 className="h-5 w-5 text-emerald-600" />;
    }
    return <Bell className="h-5 w-5 text-slate-500" />;
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Hospital Notification Center</h1>
          <p className="text-sm text-slate-500 mt-1">
            Real-time operational alerts, queue congestion warnings, and patient activity updates.
          </p>
        </div>
        <div className="flex items-center space-x-3">
          <div className="inline-flex rounded-lg border border-slate-200 bg-white p-1">
            <button
              type="button"
              onClick={() => setFilter('all')}
              className={`px-3 py-1.5 text-xs font-medium rounded-md transition ${
                filter === 'all' ? 'bg-sky-50 text-sky-700' : 'text-slate-600 hover:text-slate-900'
              }`}
            >
              All ({notifications.length})
            </button>
            <button
              type="button"
              onClick={() => setFilter('unread')}
              className={`px-3 py-1.5 text-xs font-medium rounded-md transition ${
                filter === 'unread' ? 'bg-sky-50 text-sky-700' : 'text-slate-600 hover:text-slate-900'
              }`}
            >
              Unread ({unreadCount})
            </button>
          </div>
          <Button
            variant="secondary"
            size="sm"
            onClick={() => markAllMutation.mutate()}
            disabled={unreadCount === 0 || markAllMutation.isPending}
          >
            <CheckCheck className="h-4 w-4 mr-1.5" />
            Mark All Read
          </Button>
        </div>
      </div>

      <Card>
        {isLoading ? (
          <div className="p-8 space-y-4">
            {[1, 2, 3].map((i) => (
              <div key={i} className="animate-pulse flex space-x-4">
                <div className="rounded-xl bg-slate-200 h-10 w-10"></div>
                <div className="flex-1 space-y-2 py-1">
                  <div className="h-4 bg-slate-200 rounded w-1/3"></div>
                  <div className="h-3 bg-slate-200 rounded w-2/3"></div>
                </div>
              </div>
            ))}
          </div>
        ) : displayed.length === 0 ? (
          <div className="py-12 text-center">
            <Bell className="h-10 w-10 text-slate-300 mx-auto mb-3" />
            <p className="text-sm font-medium text-slate-900">No notifications to display</p>
            <p className="text-xs text-slate-500 mt-1">
              You are all caught up on hospital queue alerts.
            </p>
          </div>
        ) : (
          <div className="divide-y divide-slate-100">
            {displayed.map((item) => (
              <div
                key={item.id}
                className={`p-4 flex items-start justify-between gap-4 transition-colors ${
                  item.is_read ? 'bg-white' : 'bg-sky-50/50'
                }`}
              >
                <div className="flex items-start space-x-3.5">
                  <div className="p-2.5 rounded-xl bg-slate-100 mt-0.5">{getIcon(item)}</div>
                  <div>
                    <div className="flex items-center space-x-2">
                      <h3 className={`text-sm ${item.is_read ? 'font-medium text-slate-800' : 'font-semibold text-slate-900'}`}>
                        {item.title}
                      </h3>
                      {!item.is_read && (
                        <span className="inline-block w-2 h-2 rounded-full bg-sky-600" />
                      )}
                      {item.priority === 'high' || item.priority === 'urgent' ? (
                        <Badge variant="warning">{item.priority.toUpperCase()}</Badge>
                      ) : null}
                    </div>
                    <p className="text-sm text-slate-600 mt-1">{item.body}</p>
                    <div className="flex items-center space-x-3 mt-2 text-xs text-slate-400">
                      <span className="flex items-center">
                        <Clock className="h-3.5 w-3.5 mr-1" />
                        {new Date(item.created_at).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                      </span>
                      <span>Type: {item.notification_type}</span>
                    </div>
                  </div>
                </div>
                {!item.is_read && (
                  <button
                    type="button"
                    onClick={() => markReadMutation.mutate(item.id)}
                    className="text-xs font-medium text-sky-600 hover:text-sky-800 whitespace-nowrap px-2.5 py-1 rounded-md hover:bg-sky-50"
                  >
                    Mark read
                  </button>
                )}
              </div>
            ))}
          </div>
        )}
      </Card>
    </div>
  );
};
