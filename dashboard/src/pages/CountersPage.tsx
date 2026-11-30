import React, { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { Card } from '../components/Card';
import { Button } from '../components/Button';
import { Badge } from '../components/Badge';
import { Plus, User, Play, Pause } from 'lucide-react';
import { api } from '../services/api';
import { CounterModal } from '../components/CounterModal';

export const CountersPage: React.FC = () => {
  const queryClient = useQueryClient();
  const [isModalOpen, setIsModalOpen] = useState(false);

  const { data: counters = [], isLoading, refetch } = useQuery({
    queryKey: ['counters'],
    queryFn: () => api.getCounters(),
  });

  const updateStatusMutation = useMutation({
    mutationFn: ({ id, status }: { id: string; status: 'active' | 'paused' | 'inactive' }) =>
      api.updateCounterStatus(id, status),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['counters'] });
    },
  });

  return (
    <div className="space-y-6">
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-900">Reception & Service Counters</h1>
          <p className="text-slate-500 text-sm mt-0.5">
            Manage physical consultation desks, counter staff assignments, and desk operational states.
          </p>
        </div>
        <Button onClick={() => setIsModalOpen(true)}>
          <Plus className="h-4 w-4 mr-2" /> Add Counter
        </Button>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-5">
        {isLoading ? (
          <div className="col-span-full py-12 text-center text-slate-400">Loading counters...</div>
        ) : (
          counters.map((counter) => (
            <Card key={counter.id} className="relative overflow-hidden">
              <div className="flex items-center justify-between mb-4">
                <span className="font-mono text-xs font-bold bg-slate-100 text-slate-700 px-2 py-1 rounded">
                  {counter.counter_number}
                </span>
                <Badge
                  variant={
                    counter.status === 'active'
                      ? 'success'
                      : counter.status === 'paused'
                      ? 'warning'
                      : 'default'
                  }
                >
                  {counter.status.toUpperCase()}
                </Badge>
              </div>

              <h3 className="text-base font-bold text-slate-900">{counter.name}</h3>

              <div className="mt-4 pt-3 border-t border-slate-100 text-xs text-slate-500 space-y-1">
                <div className="flex items-center space-x-1.5 text-slate-600">
                  <User className="h-3.5 w-3.5 text-slate-400" />
                  <span className="font-medium">{counter.assigned_staff_name || 'Staff Member'}</span>
                </div>
              </div>

              <div className="mt-5 flex space-x-2">
                {counter.status === 'active' ? (
                  <Button
                    size="sm"
                    variant="outline"
                    className="w-full text-xs"
                    onClick={() =>
                      updateStatusMutation.mutate({ id: counter.id, status: 'paused' })
                    }
                  >
                    <Pause className="h-3.5 w-3.5 mr-1" /> Pause Desk
                  </Button>
                ) : (
                  <Button
                    size="sm"
                    variant="primary"
                    className="w-full text-xs"
                    onClick={() =>
                      updateStatusMutation.mutate({ id: counter.id, status: 'active' })
                    }
                  >
                    <Play className="h-3.5 w-3.5 mr-1" /> Activate Desk
                  </Button>
                )}
              </div>
            </Card>
          ))
        )}
      </div>

      <CounterModal
        isOpen={isModalOpen}
        onClose={() => setIsModalOpen(false)}
        onSuccess={() => refetch()}
      />
    </div>
  );
};
