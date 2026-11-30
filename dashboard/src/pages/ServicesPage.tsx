import React, { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { Card } from '../components/Card';
import { Button } from '../components/Button';
import { Badge } from '../components/Badge';
import { Plus, Stethoscope, Clock, Search, RefreshCw } from 'lucide-react';
import { api } from '../services/api';
import { ServiceModal } from '../components/ServiceModal';

export const ServicesPage: React.FC = () => {
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [search, setSearch] = useState('');

  const { data: services = [], isLoading, refetch } = useQuery({
    queryKey: ['services'],
    queryFn: () => api.getServices(),
  });

  const { data: departments = [] } = useQuery({
    queryKey: ['departments'],
    queryFn: () => api.getDepartments(),
  });

  const filtered = services.filter((s) =>
    s.name.toLowerCase().includes(search.toLowerCase()) ||
    (s.department_name && s.department_name.toLowerCase().includes(search.toLowerCase()))
  );

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Hospital Services</h1>
          <p className="text-slate-500 text-sm mt-0.5">
            Configure medical consultations, examination procedures, and average service durations.
          </p>
        </div>
        <Button onClick={() => setIsModalOpen(true)}>
          <Plus className="h-4 w-4 mr-2" /> Add Service
        </Button>
      </div>

      <Card
        title={`Configured Services (${services.length})`}
        action={
          <div className="flex items-center space-x-2">
            <div className="relative w-56">
              <Search className="h-4 w-4 absolute left-2.5 top-2.5 text-slate-400" />
              <input
                type="text"
                value={search}
                onChange={(e) => setSearch(e.target.value)}
                placeholder="Search service..."
                className="w-full pl-8 pr-3 py-1.5 border border-slate-300 rounded-lg text-xs focus:ring-2 focus:ring-sky-500 focus:outline-none"
              />
            </div>
            <button
              onClick={() => refetch()}
              className="p-1.5 border border-slate-300 rounded-lg text-slate-500 hover:bg-slate-50"
            >
              <RefreshCw className="h-4 w-4" />
            </button>
          </div>
        }
      >
        <div className="border border-slate-200 rounded-xl overflow-hidden mt-2">
          <table className="min-w-full divide-y divide-slate-200 text-sm">
            <thead className="bg-slate-50">
              <tr>
                <th className="px-5 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                  Service Name
                </th>
                <th className="px-5 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                  Department
                </th>
                <th className="px-5 py-3 text-left font-semibold text-slate-600 text-xs uppercase tracking-wider">
                  Estimated Duration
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
                    Loading services...
                  </td>
                </tr>
              ) : filtered.length === 0 ? (
                <tr>
                  <td colSpan={4} className="px-5 py-12 text-center text-slate-400">
                    No services found.
                  </td>
                </tr>
              ) : (
                filtered.map((service) => (
                  <tr key={service.id} className="hover:bg-slate-50/80 transition-colors">
                    <td className="px-5 py-4 whitespace-nowrap">
                      <div className="flex items-center space-x-3">
                        <div className="p-2 bg-sky-50 text-sky-600 rounded-lg">
                          <Stethoscope className="h-5 w-5" />
                        </div>
                        <span className="font-semibold text-slate-800">{service.name}</span>
                      </div>
                    </td>
                    <td className="px-5 py-4 whitespace-nowrap text-slate-600 text-xs font-medium">
                      {service.department_name || 'General'}
                    </td>
                    <td className="px-5 py-4 whitespace-nowrap text-slate-700 text-xs font-semibold">
                      <span className="inline-flex items-center">
                        <Clock className="h-3.5 w-3.5 mr-1 text-slate-400" />
                        ~{service.estimated_service_minutes} min / patient
                      </span>
                    </td>
                    <td className="px-5 py-4 whitespace-nowrap">
                      <Badge variant={service.is_active ? 'success' : 'default'}>
                        {service.is_active ? 'Available' : 'Inactive'}
                      </Badge>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </Card>

      <ServiceModal
        isOpen={isModalOpen}
        departments={departments}
        onClose={() => setIsModalOpen(false)}
        onSuccess={() => refetch()}
      />
    </div>
  );
};
