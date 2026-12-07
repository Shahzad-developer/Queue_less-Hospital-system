import React, { useState } from 'react';
import { Modal } from './Modal';
import { Button } from './Button';
import { Department, Service } from '../types';
import { api } from '../services/api';

interface QueueConfigModalProps {
  isOpen: boolean;
  departments: Department[];
  services: Service[];
  onClose: () => void;
  onSuccess: () => void;
}

export const QueueConfigModal: React.FC<QueueConfigModalProps> = ({
  isOpen,
  departments,
  services,
  onClose,
  onSuccess,
}) => {
  const [departmentId, setDepartmentId] = useState(departments[0]?.id || '');
  const [serviceId, setServiceId] = useState('');
  const [queueName, setQueueName] = useState('');
  const [prefix, setPrefix] = useState('A');
  const [loading, setLoading] = useState(false);
  const [seeding, setSeeding] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const filteredServices = services.filter((s) => s.department_id === departmentId);

  const handleSeedDefaults = async () => {
    setSeeding(true);
    setError(null);
    try {
      const { data: opdDeptId } = await api.createDepartment(
        'General Outpatient (OPD)',
        'Primary consultations and follow-ups'
      );
      if (opdDeptId) {
        await api.createService(opdDeptId, 'General Consultation', 15, 'Doctor outpatient visit');
        await api.createCounter('OPD Reception Desk 1', 'C-01', opdDeptId);
      }
      onSuccess();
    } catch (err: any) {
      setError(err.message || 'Failed to initialize default department and service. Make sure you are signed in.');
    } finally {
      setSeeding(false);
    }
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!departmentId || !serviceId) {
      setError('Please select both department and service');
      return;
    }
    setLoading(true);
    setError(null);
    try {
      await api.createQueue(departmentId, serviceId, queueName, prefix);
      onSuccess();
      onClose();
    } catch (err: any) {
      setError(err.message || 'Failed to create queue');
    } finally {
      setLoading(false);
    }
  };

  return (
    <Modal
      isOpen={isOpen}
      onClose={onClose}
      title="Create / Activate Queue"
      description="Initialize a virtual queue for today linked to a specific hospital service."
    >
      <form onSubmit={handleSubmit} className="space-y-4">
        {error && (
          <div className="p-3 bg-red-50 text-red-700 text-xs rounded-lg border border-red-200">
            {error}
          </div>
        )}
        {departments.length === 0 && (
          <div className="p-3 bg-amber-50 border border-amber-200 rounded-lg text-xs text-amber-800 space-y-2">
            <p className="font-medium">No departments or services found for this hospital yet.</p>
            <Button
              type="button"
              size="sm"
              variant="secondary"
              disabled={seeding}
              onClick={handleSeedDefaults}
            >
              {seeding ? 'Creating...' : '1-Click Setup: Add OPD Department, Service & Counter'}
            </Button>
          </div>
        )}
        <div>
          <label className="block text-xs font-semibold text-slate-700 mb-1 uppercase tracking-wider">
            Department *
          </label>
          <select
            required
            value={departmentId}
            onChange={(e) => {
              setDepartmentId(e.target.value);
              setServiceId('');
            }}
            className="w-full px-3 py-2 border border-slate-300 rounded-lg text-sm focus:ring-2 focus:ring-sky-500 focus:outline-none"
          >
            <option value="">Select Department...</option>
            {departments.map((d) => (
              <option key={d.id} value={d.id}>
                {d.name}
              </option>
            ))}
          </select>
        </div>
        <div>
          <label className="block text-xs font-semibold text-slate-700 mb-1 uppercase tracking-wider">
            Service *
          </label>
          <select
            required
            value={serviceId}
            onChange={(e) => {
              setServiceId(e.target.value);
              const svc = services.find((s) => s.id === e.target.value);
              if (svc && !queueName) {
                setQueueName(`${svc.name} Queue`);
              }
            }}
            className="w-full px-3 py-2 border border-slate-300 rounded-lg text-sm focus:ring-2 focus:ring-sky-500 focus:outline-none"
          >
            <option value="">Select Service...</option>
            {filteredServices.map((s) => (
              <option key={s.id} value={s.id}>
                {s.name} (~{s.estimated_service_minutes} min)
              </option>
            ))}
          </select>
        </div>
        <div className="grid grid-cols-3 gap-3">
          <div className="col-span-2">
            <label className="block text-xs font-semibold text-slate-700 mb-1 uppercase tracking-wider">
              Queue Display Name *
            </label>
            <input
              type="text"
              required
              value={queueName}
              onChange={(e) => setQueueName(e.target.value)}
              placeholder="e.g. Triage Queue A"
              className="w-full px-3 py-2 border border-slate-300 rounded-lg text-sm focus:ring-2 focus:ring-sky-500 focus:outline-none"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold text-slate-700 mb-1 uppercase tracking-wider">
              Prefix *
            </label>
            <input
              type="text"
              required
              maxLength={3}
              value={prefix}
              onChange={(e) => setPrefix(e.target.value.toUpperCase())}
              placeholder="A"
              className="w-full px-3 py-2 border border-slate-300 rounded-lg text-sm font-bold uppercase focus:ring-2 focus:ring-sky-500 focus:outline-none text-center"
            />
          </div>
        </div>
        <div className="flex justify-end space-x-3 pt-3 border-t border-slate-100">
          <Button type="button" variant="outline" onClick={onClose} disabled={loading}>
            Cancel
          </Button>
          <Button type="submit" disabled={loading}>
            {loading ? 'Activating...' : 'Activate Queue'}
          </Button>
        </div>
      </form>
    </Modal>
  );
};
