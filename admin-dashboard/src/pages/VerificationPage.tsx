import React, { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { CheckCircle, XCircle, Eye, FileText, ShieldAlert, Ban, RotateCcw } from 'lucide-react';
import { AdminCard } from '../components/AdminCard';
import { adminApi } from '../services/adminApi';
import { VerificationRequest, VerificationChecklist, VerificationStatus } from '../types';

const DEFAULT_CHECKLIST: VerificationChecklist = {
  registration_certificate: false,
  operating_license: false,
  official_address: false,
  authorized_representative: false,
  official_contact: false,
  supporting_documents: false,
};

export const VerificationPage: React.FC = () => {
  const queryClient = useQueryClient();
  const [selectedReq, setSelectedReq] = useState<VerificationRequest | null>(null);
  const [checklist, setChecklist] = useState<VerificationChecklist>(DEFAULT_CHECKLIST);
  const [reviewNotes, setReviewNotes] = useState('');
  const [statusFilter, setStatusFilter] = useState<string>('all');
  const [actionError, setActionError] = useState<string | null>(null);

  const { data: requests = [], isLoading } = useQuery({
    queryKey: ['admin-verification-requests'],
    queryFn: () => adminApi.getVerificationRequests(),
  });

  const { data: documents = [] } = useQuery({
    queryKey: ['admin-verification-docs', selectedReq?.business_id],
    queryFn: () => adminApi.getVerificationDocuments(selectedReq!.business_id),
    enabled: Boolean(selectedReq?.business_id),
  });

  const reviewMutation = useMutation({
    mutationFn: ({ status }: { status: VerificationStatus }) =>
      adminApi.reviewHospitalVerification(selectedReq!.business_id, status, reviewNotes, checklist),
    onSuccess: () => {
      setActionError(null);
      queryClient.invalidateQueries({ queryKey: ['admin-verification-requests'] });
      queryClient.invalidateQueries({ queryKey: ['admin-hospitals'] });
      queryClient.invalidateQueries({ queryKey: ['platform-overview-stats'] });
      setSelectedReq(null);
      setReviewNotes('');
    },
    onError: (err) => {
      setActionError((err as Error).message);
    },
  });

  const handleOpenDocument = async (docId: string) => {
    try {
      const signedUrl = await adminApi.getDocumentSignedUrl(docId);
      window.open(signedUrl, '_blank', 'noopener,noreferrer');
    } catch (err) {
      setActionError((err as Error).message);
    }
  };

  const filteredRequests = requests.filter(
    (r) => statusFilter === 'all' || r.status === statusFilter
  );

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-100">Hospital KYC & Verification</h1>
          <p className="text-sm text-slate-400 mt-1">
            Review healthcare licenses, private verification documents, and approve or suspend hospitals.
          </p>
        </div>

        <select
          value={statusFilter}
          onChange={(e) => setStatusFilter(e.target.value)}
          className="px-3 py-2 bg-slate-900 border border-slate-800 rounded-lg text-xs text-slate-200"
        >
          <option value="all">All Requests ({requests.length})</option>
          <option value="pending">Pending</option>
          <option value="under_review">Under Review</option>
          <option value="verified">Verified</option>
          <option value="rejected">Rejected</option>
          <option value="suspended">Suspended</option>
        </select>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Request List */}
        <div className="lg:col-span-1 space-y-3">
          <AdminCard title="Verification Queue">
            {isLoading ? (
              <p className="text-xs text-slate-400 py-4">Loading requests...</p>
            ) : filteredRequests.length === 0 ? (
              <p className="text-xs text-slate-500 py-6 text-center">No verification requests found.</p>
            ) : (
              <div className="divide-y divide-slate-800">
                {filteredRequests.map((req) => (
                  <button
                    key={req.id}
                    type="button"
                    onClick={() => {
                      setSelectedReq(req);
                      setChecklist(req.checklist || DEFAULT_CHECKLIST);
                      setReviewNotes(req.review_notes || '');
                      setActionError(null);
                    }}
                    className={`w-full text-left py-3 px-2 rounded-lg transition ${
                      selectedReq?.id === req.id ? 'bg-slate-800/80' : 'hover:bg-slate-800/40'
                    }`}
                  >
                    <div className="flex items-center justify-between">
                      <span className="text-sm font-semibold text-slate-100">{req.business_name}</span>
                      <span className="text-[10px] uppercase font-bold px-2 py-0.5 rounded bg-slate-950 text-sky-400 border border-slate-800">
                        {req.status.replace('_', ' ')}
                      </span>
                    </div>
                    <p className="text-xs text-slate-500 mt-1">
                      Submitted {new Date(req.submitted_at).toLocaleDateString()}
                    </p>
                  </button>
                ))}
              </div>
            )}
          </AdminCard>
        </div>

        {/* Review Workspace */}
        <div className="lg:col-span-2">
          {!selectedReq ? (
            <AdminCard>
              <div className="py-16 text-center">
                <ShieldAlert className="h-10 w-10 text-slate-600 mx-auto mb-3" />
                <p className="text-sm font-medium text-slate-300">Select a hospital verification request</p>
                <p className="text-xs text-slate-500 mt-1">
                  Inspect private KYC documents, complete the compliance checklist, and issue a decision.
                </p>
              </div>
            </AdminCard>
          ) : (
            <AdminCard title={`Reviewing: ${selectedReq.business_name}`}>
              {actionError && (
                <div className="mb-4 p-3 rounded-lg bg-red-950/60 border border-red-800 text-xs text-red-300">
                  {actionError}
                </div>
              )}

              {/* Checklist */}
              <div className="mb-6">
                <h3 className="text-xs font-semibold uppercase tracking-wider text-slate-400 mb-3">
                  Configurable KYC Checklist
                </h3>
                <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5">
                  {(Object.keys(DEFAULT_CHECKLIST) as Array<keyof VerificationChecklist>).map((key) => (
                    <label
                      key={key}
                      className="flex items-center space-x-2.5 p-2.5 rounded-lg bg-slate-950 border border-slate-800 text-xs text-slate-200 cursor-pointer"
                    >
                      <input
                        type="checkbox"
                        checked={Boolean(checklist[key])}
                        onChange={(e) => setChecklist((prev) => ({ ...prev, [key]: e.target.checked }))}
                        className="rounded border-slate-700 bg-slate-900 text-sky-500"
                      />
                      <span>{key.replace(/_/g, ' ').replace(/\b\w/g, (c) => c.toUpperCase())}</span>
                    </label>
                  ))}
                </div>
              </div>

              {/* Documents */}
              <div className="mb-6">
                <h3 className="text-xs font-semibold uppercase tracking-wider text-slate-400 mb-3">
                  Private Verification Documents ({documents.length})
                </h3>
                {documents.length === 0 ? (
                  <p className="text-xs text-slate-500 p-3 rounded-lg bg-slate-950 border border-slate-800">
                    No private documents uploaded yet for this hospital.
                  </p>
                ) : (
                  <div className="space-y-2">
                    {documents.map((doc) => (
                      <div
                        key={doc.id}
                        className="flex items-center justify-between p-3 rounded-lg bg-slate-950 border border-slate-800 text-xs"
                      >
                        <div className="flex items-center space-x-3">
                          <FileText className="h-4 w-4 text-sky-400" />
                          <div>
                            <p className="font-medium text-slate-200">{doc.file_name}</p>
                            <p className="text-[11px] text-slate-500">
                              {doc.document_type} · v{doc.version} · {(doc.file_size_bytes / 1024).toFixed(1)} KB
                            </p>
                          </div>
                        </div>
                        <button
                          type="button"
                          onClick={() => handleOpenDocument(doc.id)}
                          className="px-2.5 py-1.5 rounded bg-slate-800 hover:bg-slate-700 text-sky-400 flex items-center"
                        >
                          <Eye className="h-3.5 w-3.5 mr-1" /> Signed View
                        </button>
                      </div>
                    ))}
                  </div>
                )}
              </div>

              {/* Notes */}
              <div className="mb-5">
                <label className="block text-xs font-semibold uppercase tracking-wider text-slate-400 mb-2">
                  Internal Review Notes / Rejection Reason
                </label>
                <textarea
                  rows={3}
                  value={reviewNotes}
                  onChange={(e) => setReviewNotes(e.target.value)}
                  placeholder="Enter review findings, missing license details, or suspension justification..."
                  className="w-full p-3 bg-slate-950 border border-slate-800 rounded-xl text-xs text-slate-200 focus:outline-none focus:ring-1 focus:ring-sky-500"
                />
              </div>

              {/* Decision Actions */}
              <div className="flex flex-wrap gap-2.5">
                <button
                  type="button"
                  disabled={reviewMutation.isPending}
                  onClick={() => reviewMutation.mutate({ status: 'under_review' })}
                  className="px-3.5 py-2 rounded-lg bg-sky-700 hover:bg-sky-600 text-white text-xs font-semibold"
                >
                  Mark Under Review
                </button>
                <button
                  type="button"
                  disabled={reviewMutation.isPending}
                  onClick={() => reviewMutation.mutate({ status: 'verified' })}
                  className="px-3.5 py-2 rounded-lg bg-emerald-600 hover:bg-emerald-500 text-white text-xs font-semibold flex items-center"
                >
                  <CheckCircle className="h-4 w-4 mr-1.5" /> Approve & Verify
                </button>
                <button
                  type="button"
                  disabled={reviewMutation.isPending}
                  onClick={() => reviewMutation.mutate({ status: 'rejected' })}
                  className="px-3.5 py-2 rounded-lg bg-rose-700 hover:bg-rose-600 text-white text-xs font-semibold flex items-center"
                >
                  <XCircle className="h-4 w-4 mr-1.5" /> Reject
                </button>
                <button
                  type="button"
                  disabled={reviewMutation.isPending}
                  onClick={() => reviewMutation.mutate({ status: 'suspended' })}
                  className="px-3.5 py-2 rounded-lg bg-red-800 hover:bg-red-700 text-white text-xs font-semibold flex items-center"
                >
                  <Ban className="h-4 w-4 mr-1.5" /> Suspend
                </button>
                {selectedReq.status === 'suspended' && (
                  <button
                    type="button"
                    disabled={reviewMutation.isPending}
                    onClick={() => reviewMutation.mutate({ status: 'verified' })}
                    className="px-3.5 py-2 rounded-lg bg-teal-600 hover:bg-teal-500 text-white text-xs font-semibold flex items-center"
                  >
                    <RotateCcw className="h-4 w-4 mr-1.5" /> Restore Hospital
                  </button>
                )}
              </div>
            </AdminCard>
          )}
        </div>
      </div>
    </div>
  );
};
