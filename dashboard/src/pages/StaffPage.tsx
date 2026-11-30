import React, { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { Card } from '../components/Card';
import { Button } from '../components/Button';
import { Badge } from '../components/Badge';
import { Plus, Mail, RefreshCw } from 'lucide-react';
import { api } from '../services/api';
import { StaffInviteModal } from '../components/StaffInviteModal';

export const StaffPage: React.FC = () => {
  const [isInviteModalOpen, setIsInviteModalOpen] = useState(false);

  const { data: staffMembers = [], isLoading, refetch } = useQuery({
    queryKey: ['staff-members'],
    queryFn: () => api.getStaffMembers(),
  });

  const { data: pendingInvitations = [], refetch: refetchInvitations } = useQuery({
    queryKey: ['pending-invitations'],
    queryFn: () => api.getPendingInvitations(),
  });

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Hospital Staff & Permissions</h1>
          <p className="text-slate-500 text-sm mt-0.5">
            Manage Owners, Managers, and Counter Staff with strict Role-Based Access Control (RBAC).
          </p>
        </div>
        <Button onClick={() => setIsInviteModalOpen(true)}>
          <Plus className="h-4 w-4 mr-2" /> Invite Staff Member
        </Button>
      </div>

      {/* Staff Members List */}
      <Card
        title={`Authorized Personnel (${staffMembers.length})`}
        subtitle="Staff members with verified organization credentials"
        action={
          <button
            onClick={() => refetch()}
            className="p-1.5 border border-slate-300 rounded-lg text-slate-500 hover:bg-slate-50"
          >
            <RefreshCw className="h-4 w-4" />
          </button>
        }
      >
        <div className="border border-slate-200 rounded-xl overflow-hidden mt-2">
          <table className="min-w-full divide-y divide-slate-200 text-sm">
            <thead className="bg-slate-50">
              <tr>
                <th className="px-5 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                  Name
                </th>
                <th className="px-5 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                  Email
                </th>
                <th className="px-5 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                  Organization Role
                </th>
                <th className="px-5 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                  Status
                </th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200 bg-white">
              {isLoading ? (
                <tr>
                  <td colSpan={4} className="px-5 py-8 text-center text-slate-400">
                    Loading personnel...
                  </td>
                </tr>
              ) : (
                staffMembers.map((member) => (
                  <tr key={member.id} className="hover:bg-slate-50/80 transition-colors">
                    <td className="px-5 py-4 whitespace-nowrap">
                      <div className="flex items-center space-x-3">
                        <div className="w-8 h-8 rounded-full bg-sky-100 text-sky-800 flex items-center justify-center font-bold text-xs">
                          {member.full_name?.charAt(0) || 'S'}
                        </div>
                        <span className="font-semibold text-slate-800">{member.full_name}</span>
                      </div>
                    </td>
                    <td className="px-5 py-4 whitespace-nowrap text-slate-500 text-xs">
                      {member.email}
                    </td>
                    <td className="px-5 py-4 whitespace-nowrap">
                      <span
                        className={`inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold ${
                          member.role === 'owner'
                            ? 'bg-purple-100 text-purple-800'
                            : member.role === 'manager'
                            ? 'bg-sky-100 text-sky-800'
                            : 'bg-slate-100 text-slate-700'
                        }`}
                      >
                        {member.role.toUpperCase()}
                      </span>
                    </td>
                    <td className="px-5 py-4 whitespace-nowrap">
                      <Badge variant="success">ACTIVE</Badge>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </Card>

      {/* Pending Invitations */}
      {pendingInvitations.length > 0 && (
        <Card title="Pending Staff Invitations" subtitle="Invited members who have not yet accepted their token link">
          <div className="divide-y divide-slate-100">
            {pendingInvitations.map((inv) => (
              <div key={inv.id} className="py-3 flex items-center justify-between text-sm">
                <div className="flex items-center space-x-3">
                  <Mail className="h-4 w-4 text-slate-400" />
                  <span className="font-medium text-slate-700">{inv.invited_email}</span>
                  <span className="text-xs text-slate-400">Role: {inv.role}</span>
                </div>
                <Badge variant="warning">PENDING ACCEPTANCE</Badge>
              </div>
            ))}
          </div>
        </Card>
      )}

      <StaffInviteModal
        isOpen={isInviteModalOpen}
        onClose={() => setIsInviteModalOpen(false)}
        onSuccess={() => {
          refetch();
          refetchInvitations();
        }}
      />
    </div>
  );
};
