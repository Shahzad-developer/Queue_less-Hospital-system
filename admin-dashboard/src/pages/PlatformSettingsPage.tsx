import React, { useState, useEffect } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { Save, CheckCircle2 } from 'lucide-react';
import { AdminCard } from '../components/AdminCard';
import { adminApi } from '../services/adminApi';

export const PlatformSettingsPage: React.FC = () => {
  const queryClient = useQueryClient();
  const [maintenanceMode, setMaintenanceMode] = useState(false);
  const [allowCustomerReg, setAllowCustomerReg] = useState(true);
  const [allowHospitalReg, setAllowHospitalReg] = useState(true);
  const [contactEmail, setContactEmail] = useState('support@queueless.health');
  const [savedBanner, setSavedBanner] = useState(false);

  const { data: settings, isLoading } = useQuery({
    queryKey: ['admin-platform-settings'],
    queryFn: () => adminApi.getPlatformSettings(),
  });

  useEffect(() => {
    if (settings) {
      setMaintenanceMode(settings.maintenance_mode);
      setAllowCustomerReg(settings.allow_customer_registration);
      setAllowHospitalReg(settings.allow_hospital_registration);
      setContactEmail(settings.platform_contact_email);
    }
  }, [settings]);

  const updateMutation = useMutation({
    mutationFn: () =>
      adminApi.updatePlatformSettings({
        maintenance_mode: maintenanceMode,
        allow_customer_registration: allowCustomerReg,
        allow_hospital_registration: allowHospitalReg,
        platform_contact_email: contactEmail,
      }),
    onSuccess: () => {
      setSavedBanner(true);
      queryClient.invalidateQueries({ queryKey: ['admin-platform-settings'] });
      setTimeout(() => setSavedBanner(false), 3000);
    },
  });

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-slate-100">Platform Configuration</h1>
        <p className="text-sm text-slate-400 mt-1">
          Global platform availability, registration gates, and KYC requirements (server-authorized & audited).
        </p>
      </div>

      {savedBanner && (
        <div className="p-3 rounded-xl bg-emerald-950/60 border border-emerald-800 text-emerald-300 text-xs flex items-center space-x-2">
          <CheckCircle2 className="h-4 w-4" />
          <span>Platform settings saved and recorded in audit logs.</span>
        </div>
      )}

      <AdminCard title="Access & Registration Controls">
        {isLoading ? (
          <p className="text-xs text-slate-400">Loading settings...</p>
        ) : (
          <div className="space-y-4 text-xs">
            <label className="flex items-center justify-between p-3 rounded-xl bg-slate-950 border border-slate-800 cursor-pointer">
              <div>
                <p className="font-semibold text-slate-200">Platform Maintenance Mode</p>
                <p className="text-slate-500">Temporarily restrict non-admin API operations during maintenance</p>
              </div>
              <input
                type="checkbox"
                checked={maintenanceMode}
                onChange={(e) => setMaintenanceMode(e.target.checked)}
                className="h-4 w-4"
              />
            </label>

            <label className="flex items-center justify-between p-3 rounded-xl bg-slate-950 border border-slate-800 cursor-pointer">
              <div>
                <p className="font-semibold text-slate-200">Allow Customer Registration</p>
                <p className="text-slate-500">Permit new patients to create QueueLess mobile accounts</p>
              </div>
              <input
                type="checkbox"
                checked={allowCustomerReg}
                onChange={(e) => setAllowCustomerReg(e.target.checked)}
                className="h-4 w-4"
              />
            </label>

            <label className="flex items-center justify-between p-3 rounded-xl bg-slate-950 border border-slate-800 cursor-pointer">
              <div>
                <p className="font-semibold text-slate-200">Allow Hospital Registration</p>
                <p className="text-slate-500">Permit healthcare organizations to submit onboarding & KYC applications</p>
              </div>
              <input
                type="checkbox"
                checked={allowHospitalReg}
                onChange={(e) => setAllowHospitalReg(e.target.checked)}
                className="h-4 w-4"
              />
            </label>

            <div>
              <label className="block font-semibold text-slate-300 mb-1.5">Platform Support Email</label>
              <input
                type="email"
                value={contactEmail}
                onChange={(e) => setContactEmail(e.target.value)}
                className="w-full px-3.5 py-2 bg-slate-950 border border-slate-800 rounded-lg text-slate-200"
              />
            </div>

            <button
              type="button"
              disabled={updateMutation.isPending}
              onClick={() => updateMutation.mutate()}
              className="px-4 py-2 bg-sky-600 hover:bg-sky-500 text-white font-semibold rounded-lg inline-flex items-center"
            >
              <Save className="h-4 w-4 mr-1.5" /> Save Global Configuration
            </button>
          </div>
        )}
      </AdminCard>
    </div>
  );
};
