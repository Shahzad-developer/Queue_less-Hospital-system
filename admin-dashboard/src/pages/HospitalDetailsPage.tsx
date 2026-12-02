import React from 'react';
import { useParams, Link } from 'react-router-dom';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { ArrowLeft, Building, Users, Layers, Activity, CheckCircle2, Ban } from 'lucide-react';
import { AdminCard } from '../components/AdminCard';
import { adminApi } from '../services/adminApi';

export const HospitalDetailsPage: React.FC = () => {
  const { id } = useParams<{ id: string }>();
  const queryClient = useQueryClient();

  const { data, isLoading } = useQuery({
    queryKey: ['admin-hospital-details', id],
    queryFn: () => adminApi.getHospitalDetails(id!),
    enabled: Boolean(id),
  });

  const statusMutation = useMutation({
    mutationFn: ({ status, notes }: { status: 'verified' | 'suspended'; notes: string }) =>
      adminApi.reviewHospitalVerification(id!, status, notes),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['admin-hospital-details', id] });
      queryClient.invalidateQueries({ queryKey: ['admin-hospitals'] });
    },
  });

  if (isLoading) {
    return <div className="p-8 text-sm text-slate-400">Loading hospital details...</div>;
  }

  if (!data?.hospital) {
    return <div className="p-8 text-sm text-rose-400">Hospital record not found.</div>;
  }

  const { hospital, members, departments, services, counters, queues, tickets } = data;

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div className="flex items-center space-x-3">
          <Link to="/organizations" className="p-2 rounded-lg bg-slate-900 border border-slate-800 text-slate-400 hover:text-slate-200">
            <ArrowLeft className="h-4 w-4" />
          </Link>
          <div>
            <h1 className="text-2xl font-bold text-slate-100">{hospital.name}</h1>
            <p className="text-xs text-slate-400">Business ID: {hospital.id}</p>
          </div>
        </div>

        <div className="flex items-center space-x-3">
          {hospital.verification_status !== 'verified' && (
            <button
              type="button"
              onClick={() => statusMutation.mutate({ status: 'verified', notes: 'Approved via Hospital Admin Profile' })}
              className="px-3.5 py-2 bg-emerald-600 hover:bg-emerald-500 text-white text-xs font-semibold rounded-lg flex items-center"
            >
              <CheckCircle2 className="h-4 w-4 mr-1.5" /> Approve Verification
            </button>
          )}
          {hospital.verification_status !== 'suspended' && (
            <button
              type="button"
              onClick={() => statusMutation.mutate({ status: 'suspended', notes: 'Suspended by Platform Administrator' })}
              className="px-3.5 py-2 bg-red-600 hover:bg-red-500 text-white text-xs font-semibold rounded-lg flex items-center"
            >
              <Ban className="h-4 w-4 mr-1.5" /> Suspend Hospital
            </button>
          )}
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
        <AdminCard>
          <p className="text-xs text-slate-400">Departments</p>
          <p className="text-xl font-bold text-slate-100 mt-1 flex items-center">
            <Building className="h-4 w-4 mr-2 text-sky-400" /> {departments.length}
          </p>
        </AdminCard>
        <AdminCard>
          <p className="text-xs text-slate-400">Services & Counters</p>
          <p className="text-xl font-bold text-slate-100 mt-1 flex items-center">
            <Layers className="h-4 w-4 mr-2 text-indigo-400" /> {services.length} / {counters.length}
          </p>
        </AdminCard>
        <AdminCard>
          <p className="text-xs text-slate-400">Active Queues</p>
          <p className="text-xl font-bold text-slate-100 mt-1 flex items-center">
            <Activity className="h-4 w-4 mr-2 text-emerald-400" /> {queues.length}
          </p>
        </AdminCard>
        <AdminCard>
          <p className="text-xs text-slate-400">Historical Tickets</p>
          <p className="text-xl font-bold text-slate-100 mt-1 flex items-center">
            <Users className="h-4 w-4 mr-2 text-amber-400" /> {tickets.length}
          </p>
        </AdminCard>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <AdminCard title="Organization Metadata">
          <dl className="grid grid-cols-2 gap-y-3 text-xs">
            <dt className="text-slate-500">Verification Status</dt>
            <dd className="text-slate-200 font-semibold uppercase">{hospital.verification_status}</dd>
            <dt className="text-slate-500">Account Status</dt>
            <dd className="text-slate-200">{hospital.is_active ? 'Active' : 'Inactive'}</dd>
            <dt className="text-slate-500">Address</dt>
            <dd className="text-slate-200">{hospital.address}</dd>
            <dt className="text-slate-500">City / Country</dt>
            <dd className="text-slate-200">{[hospital.city, hospital.country].filter(Boolean).join(', ') || '—'}</dd>
            <dt className="text-slate-500">Contact Email</dt>
            <dd className="text-slate-200">{hospital.email || '—'}</dd>
            <dt className="text-slate-500">Contact Phone</dt>
            <dd className="text-slate-200">{hospital.phone || '—'}</dd>
            <dt className="text-slate-500">Website</dt>
            <dd className="text-sky-400">{hospital.website || '—'}</dd>
            <dt className="text-slate-500">Registered At</dt>
            <dd className="text-slate-200">{new Date(hospital.created_at).toLocaleString()}</dd>
          </dl>
        </AdminCard>

        <AdminCard title={`Staff & Ownership (${members.length})`}>
          {members.length === 0 ? (
            <p className="text-xs text-slate-500">No members linked to this hospital.</p>
          ) : (
            <div className="divide-y divide-slate-800 text-xs">
              {members.map((m: any) => (
                <div key={m.id} className="py-2.5 flex items-center justify-between">
                  <div>
                    <p className="font-semibold text-slate-200">{m.user_profiles?.full_name || m.user_id}</p>
                    <p className="text-slate-500">{m.user_profiles?.email}</p>
                  </div>
                  <span className="px-2 py-0.5 rounded bg-slate-800 text-sky-400 uppercase font-semibold">
                    {m.role}
                  </span>
                </div>
              ))}
            </div>
          )}
        </AdminCard>
      </div>
    </div>
  );
};
