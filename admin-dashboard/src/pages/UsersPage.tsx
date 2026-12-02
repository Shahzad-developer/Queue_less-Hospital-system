import React, { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { Search, UserX, UserCheck, Users } from 'lucide-react';
import { AdminCard } from '../components/AdminCard';
import { adminApi } from '../services/adminApi';

export const UsersPage: React.FC = () => {
  const queryClient = useQueryClient();
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState<'all' | 'active' | 'suspended'>('all');

  const { data: users = [], isLoading } = useQuery({
    queryKey: ['admin-platform-users'],
    queryFn: () => adminApi.getUsers(),
  });

  const suspendMutation = useMutation({
    mutationFn: ({ userId, suspend }: { userId: string; suspend: boolean }) =>
      adminApi.toggleUserSuspension(
        userId,
        suspend,
        suspend ? 'Suspended by Platform SuperAdmin' : undefined
      ),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['admin-platform-users'] });
    },
  });

  const filtered = users.filter((u) => {
    const matchesSearch =
      (u.full_name || '').toLowerCase().includes(search.toLowerCase()) ||
      (u.email || '').toLowerCase().includes(search.toLowerCase());
    const matchesStatus =
      statusFilter === 'all' ||
      (statusFilter === 'active' && !u.is_suspended) ||
      (statusFilter === 'suspended' && u.is_suspended);
    return matchesSearch && matchesStatus;
  });

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-100">Platform Users</h1>
        <p className="text-sm text-slate-400 mt-1">
          Manage customer and staff accounts. Suspending an account preserves all historical audit and ticket records.
        </p>
      </div>

      <AdminCard>
        <div className="flex flex-col sm:flex-row gap-3 mb-5">
          <div className="relative flex-1">
            <Search className="h-4 w-4 text-slate-500 absolute left-3 top-2.5" />
            <input
              type="text"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search user name or email..."
              className="w-full pl-9 pr-3 py-2 bg-slate-950 border border-slate-800 rounded-lg text-xs text-slate-200 focus:outline-none focus:ring-1 focus:ring-sky-500"
            />
          </div>

          <select
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value as 'all' | 'active' | 'suspended')}
            className="px-3 py-2 bg-slate-950 border border-slate-800 rounded-lg text-xs text-slate-200"
          >
            <option value="all">All Accounts</option>
            <option value="active">Active</option>
            <option value="suspended">Suspended</option>
          </select>
        </div>

        {isLoading ? (
          <p className="text-xs text-slate-400 py-8 text-center">Loading users...</p>
        ) : filtered.length === 0 ? (
          <div className="py-12 text-center">
            <Users className="h-10 w-10 text-slate-600 mx-auto mb-2" />
            <p className="text-sm text-slate-400">No users found.</p>
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="min-w-full divide-y divide-slate-800 text-xs">
              <thead>
                <tr className="text-left text-slate-400 uppercase tracking-wider">
                  <th className="py-3 px-3">User</th>
                  <th className="py-3 px-3">Status</th>
                  <th className="py-3 px-3">Registered</th>
                  <th className="py-3 px-3 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/70 text-slate-300">
                {filtered.map((u) => (
                  <tr key={u.id} className="hover:bg-slate-800/30">
                    <td className="py-3 px-3">
                      <p className="font-semibold text-slate-100">{u.full_name || 'Unnamed User'}</p>
                      <p className="text-[11px] text-slate-500">{u.email}</p>
                    </td>
                    <td className="py-3 px-3">
                      {u.is_suspended ? (
                        <span className="px-2 py-0.5 rounded-full bg-red-950 text-red-300 border border-red-800 text-[11px]">
                          Suspended
                        </span>
                      ) : (
                        <span className="px-2 py-0.5 rounded-full bg-emerald-950 text-emerald-300 border border-emerald-800 text-[11px]">
                          Active
                        </span>
                      )}
                    </td>
                    <td className="py-3 px-3 text-slate-400">
                      {new Date(u.created_at).toLocaleDateString()}
                    </td>
                    <td className="py-3 px-3 text-right">
                      {u.is_suspended ? (
                        <button
                          type="button"
                          onClick={() => suspendMutation.mutate({ userId: u.user_id, suspend: false })}
                          className="inline-flex items-center px-2.5 py-1 rounded bg-emerald-900/50 hover:bg-emerald-800/60 text-emerald-300 font-medium"
                        >
                          <UserCheck className="h-3.5 w-3.5 mr-1" /> Restore
                        </button>
                      ) : (
                        <button
                          type="button"
                          onClick={() => suspendMutation.mutate({ userId: u.user_id, suspend: true })}
                          className="inline-flex items-center px-2.5 py-1 rounded bg-red-900/40 hover:bg-red-800/60 text-red-300 font-medium"
                        >
                          <UserX className="h-3.5 w-3.5 mr-1" /> Suspend
                        </button>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </AdminCard>
    </div>
  );
};
