import React, { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { ShieldCheck, UserPlus, UserMinus, AlertTriangle } from 'lucide-react';
import { AdminCard } from '../components/AdminCard';
import { adminApi } from '../services/adminApi';

export const AdministratorsPage: React.FC = () => {
  const queryClient = useQueryClient();
  const [targetUserId, setTargetUserId] = useState('');
  const [confirmRevokeId, setConfirmRevokeId] = useState<string | null>(null);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  const { data: admins = [], isLoading } = useQuery({
    queryKey: ['admin-platform-admins'],
    queryFn: () => adminApi.getPlatformAdmins(),
  });

  const adminMutation = useMutation({
    mutationFn: ({ userId, grant }: { userId: string; grant: boolean }) =>
      adminApi.managePlatformAdmin(userId, grant),
    onSuccess: () => {
      setErrorMsg(null);
      setTargetUserId('');
      setConfirmRevokeId(null);
      queryClient.invalidateQueries({ queryKey: ['admin-platform-admins'] });
    },
    onError: (err) => {
      setErrorMsg((err as Error).message);
    },
  });

  const activeCount = admins.filter((a) => a.is_active).length;

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-100">Platform Administrators</h1>
        <p className="text-sm text-slate-400 mt-1">
          Controlled server-side administrator access management. Self-revocation and removal of the last active administrator are blocked.
        </p>
      </div>

      {errorMsg && (
        <div className="p-3.5 rounded-xl bg-red-950/60 border border-red-800 text-red-300 text-xs flex items-center space-x-2">
          <AlertTriangle className="h-4 w-4 flex-shrink-0" />
          <span>{errorMsg}</span>
        </div>
      )}

      <AdminCard title="Provision New Administrator">
        <div className="flex flex-col sm:flex-row gap-3">
          <input
            type="text"
            value={targetUserId}
            onChange={(e) => setTargetUserId(e.target.value)}
            placeholder="Enter existing user UUID (auth.users.id)..."
            className="flex-1 px-3.5 py-2 bg-slate-950 border border-slate-800 rounded-lg text-xs text-slate-200 focus:outline-none focus:ring-1 focus:ring-sky-500"
          />
          <button
            type="button"
            disabled={!targetUserId.trim() || adminMutation.isPending}
            onClick={() => adminMutation.mutate({ userId: targetUserId.trim(), grant: true })}
            className="px-4 py-2 bg-sky-600 hover:bg-sky-500 disabled:opacity-50 text-white text-xs font-semibold rounded-lg flex items-center justify-center"
          >
            <UserPlus className="h-4 w-4 mr-1.5" /> Grant SuperAdmin Access
          </button>
        </div>
      </AdminCard>

      <AdminCard title={`Authorized Administrators (${activeCount} active)`}>
        {isLoading ? (
          <p className="text-xs text-slate-400 py-6 text-center">Loading administrators...</p>
        ) : (
          <div className="divide-y divide-slate-800 text-xs">
            {admins.map((admin) => (
              <div key={admin.id} className="py-3.5 flex items-center justify-between gap-4">
                <div className="flex items-center space-x-3">
                  <div className="p-2 rounded-lg bg-slate-800 text-sky-400">
                    <ShieldCheck className="h-4 w-4" />
                  </div>
                  <div>
                    <p className="font-semibold text-slate-100">{admin.full_name}</p>
                    <p className="text-[11px] text-slate-500">{admin.email} · {admin.user_id}</p>
                  </div>
                </div>

                <div className="flex items-center space-x-3">
                  <span
                    className={`px-2 py-0.5 rounded-full text-[11px] font-medium border ${
                      admin.is_active
                        ? 'bg-emerald-950 text-emerald-300 border-emerald-800'
                        : 'bg-slate-900 text-slate-500 border-slate-800'
                    }`}
                  >
                    {admin.is_active ? 'Active' : 'Revoked'}
                  </span>

                  {admin.is_active && (
                    confirmRevokeId === admin.user_id ? (
                      <div className="flex items-center space-x-2">
                        <button
                          type="button"
                          onClick={() => adminMutation.mutate({ userId: admin.user_id, grant: false })}
                          className="px-2.5 py-1 rounded bg-red-600 hover:bg-red-500 text-white font-semibold"
                        >
                          Confirm Revoke
                        </button>
                        <button
                          type="button"
                          onClick={() => setConfirmRevokeId(null)}
                          className="px-2 py-1 rounded bg-slate-800 text-slate-300"
                        >
                          Cancel
                        </button>
                      </div>
                    ) : (
                      <button
                        type="button"
                        disabled={activeCount <= 1}
                        onClick={() => setConfirmRevokeId(admin.user_id)}
                        className="inline-flex items-center px-2.5 py-1 rounded bg-red-950/60 hover:bg-red-900/60 disabled:opacity-40 text-red-300 border border-red-900"
                      >
                        <UserMinus className="h-3.5 w-3.5 mr-1" /> Revoke
                      </button>
                    )
                  )}
                </div>
              </div>
            ))}
          </div>
        )}
      </AdminCard>
    </div>
  );
};
