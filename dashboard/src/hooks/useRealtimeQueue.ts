import { useEffect } from 'react';
import { useQueryClient } from '@tanstack/react-query';
import { supabase } from '../services/supabase';
import { CURRENT_BUSINESS_ID } from '../services/api';

export const useRealtimeQueue = (businessId: string = CURRENT_BUSINESS_ID) => {
  const queryClient = useQueryClient();

  useEffect(() => {
    // Establish a Supabase Realtime channel for live hospital queue events
    const channel = supabase
      .channel(`realtime-queue-${businessId}`)
      .on(
        'postgres_changes',
        {
          event: '*',
          schema: 'public',
          table: 'queue_tickets',
          filter: `business_id=eq.${businessId}`,
        },
        () => {
          queryClient.invalidateQueries({ queryKey: ['active-tickets'] });
          queryClient.invalidateQueries({ queryKey: ['queue-statistics'] });
          queryClient.invalidateQueries({ queryKey: ['all-patients'] });
        }
      )
      .on(
        'postgres_changes',
        {
          event: 'INSERT',
          schema: 'public',
          table: 'ticket_events',
          filter: `business_id=eq.${businessId}`,
        },
        () => {
          queryClient.invalidateQueries({ queryKey: ['ticket-events'] });
          queryClient.invalidateQueries({ queryKey: ['queue-statistics'] });
        }
      )
      .on(
        'postgres_changes',
        {
          event: '*',
          schema: 'public',
          table: 'counters',
          filter: `business_id=eq.${businessId}`,
        },
        () => {
          queryClient.invalidateQueries({ queryKey: ['counters'] });
        }
      )
      .subscribe();

    return () => {
      supabase.removeChannel(channel);
    };
  }, [businessId, queryClient]);
};
