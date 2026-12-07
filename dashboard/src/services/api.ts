import { supabase } from './supabase';
import {
  Department,
  Service,
  Counter,
  StaffMember,
  QueueTicket,
  QueueModel,
  QueueStatistics,
  AuditLog,
  BusinessInvitation,
  BusinessRole,
  DashboardNotification,
} from '../types';

// Default Demo Hospital Business ID (used only when VITE_ENABLE_DEMO_FALLBACK=true)
export const CURRENT_BUSINESS_ID = 'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
const IS_DEMO_FALLBACK = import.meta.env.VITE_ENABLE_DEMO_FALLBACK === 'true';

let cachedBusinessId: string | null = null;

async function resolveBusinessId(explicitId?: string): Promise<string> {
  if (explicitId && explicitId !== CURRENT_BUSINESS_ID) return explicitId;
  if (cachedBusinessId) return cachedBusinessId;

  const { data: { user } } = await supabase.auth.getUser();
  if (user) {
    const { data: membership } = await supabase
      .from('business_members')
      .select('business_id')
      .eq('user_id', user.id)
      .eq('status', 'active')
      .limit(1)
      .maybeSingle();

    if (membership?.business_id) {
      cachedBusinessId = membership.business_id;
      return membership.business_id;
    }

    // Fallback for platform admin testing: pick first registered hospital
    const { data: firstBiz } = await supabase
      .from('businesses')
      .select('id')
      .order('created_at', { ascending: false })
      .limit(1)
      .maybeSingle();

    if (firstBiz?.id) {
      cachedBusinessId = firstBiz.id;
      return firstBiz.id;
    }
  }

  return explicitId || CURRENT_BUSINESS_ID;
}

export const api = {
  // ================= DEPARTMENTS =================
  async getDepartments(businessId?: string): Promise<Department[]> {
    const bizId = await resolveBusinessId(businessId);
    const { data, error } = await supabase
      .from('departments')
      .select('*')
      .eq('business_id', bizId)
      .order('name');

    if (error || !data || data.length === 0) {
      if (!IS_DEMO_FALLBACK) return [];
      return [
        { id: 'dept-1', business_id: bizId, name: 'Emergency & Trauma', description: 'Urgent medical care unit', is_active: true },
        { id: 'dept-2', business_id: bizId, name: 'General Outpatient (OPD)', description: 'Primary consultations and follow-ups', is_active: true },
        { id: 'dept-3', business_id: bizId, name: 'Pediatrics', description: 'Child healthcare and immunizations', is_active: true },
        { id: 'dept-4', business_id: bizId, name: 'Cardiology', description: 'Heart & vascular examinations', is_active: true },
      ];
    }
    return data;
  },

  async createDepartment(name: string, description?: string, businessId?: string) {
    const bizId = await resolveBusinessId(businessId);
    const res = await supabase.rpc('create_department', {
      p_business_id: bizId,
      p_name: name,
      p_description: description || null,
    });
    if (res.error) throw res.error;
    return res;
  },

  async updateDepartmentStatus(departmentId: string, isActive: boolean) {
    return await supabase
      .from('departments')
      .update({ is_active: isActive, updated_at: new Date().toISOString() })
      .eq('id', departmentId);
  },

  // ================= SERVICES =================
  async getServices(businessId?: string): Promise<Service[]> {
    const bizId = await resolveBusinessId(businessId);
    const { data, error } = await supabase
      .from('services')
      .select('*, departments(name)')
      .eq('business_id', bizId)
      .order('name');

    if (error || !data || data.length === 0) {
      if (!IS_DEMO_FALLBACK) return [];
      return [
        { id: 'svc-1', department_id: 'dept-1', business_id: bizId, name: 'Triage & Screening', estimated_service_minutes: 10, is_active: true, department_name: 'Emergency & Trauma' },
        { id: 'svc-2', department_id: 'dept-2', business_id: bizId, name: 'General Practitioner Consultation', estimated_service_minutes: 15, is_active: true, department_name: 'General Outpatient (OPD)' },
        { id: 'svc-3', department_id: 'dept-3', business_id: bizId, name: 'Pediatric Checkup', estimated_service_minutes: 20, is_active: true, department_name: 'Pediatrics' },
        { id: 'svc-4', department_id: 'dept-4', business_id: bizId, name: 'ECG & Cardiology Consultation', estimated_service_minutes: 25, is_active: true, department_name: 'Cardiology' },
      ];
    }
    return data.map((d: any) => ({
      ...d,
      department_name: d.departments?.name,
    }));
  },

  async createService(
    departmentId: string,
    name: string,
    durationMinutes: number = 15,
    description?: string,
    businessId?: string
  ) {
    const bizId = await resolveBusinessId(businessId);
    const res = await supabase.rpc('create_service', {
      p_business_id: bizId,
      p_department_id: departmentId,
      p_name: name,
      p_description: description || null,
      p_estimated_service_minutes: durationMinutes,
    });
    if (res.error) throw res.error;
    return res;
  },

  // ================= COUNTERS =================
  async getCounters(businessId?: string): Promise<Counter[]> {
    const bizId = await resolveBusinessId(businessId);
    const { data, error } = await supabase
      .from('counters')
      .select('*')
      .eq('business_id', bizId)
      .order('counter_number');

    if (error || !data || data.length === 0) {
      if (!IS_DEMO_FALLBACK) return [];
      return [
        { id: 'c-1', business_id: bizId, name: 'Triage Desk 1', counter_number: 'C-01', status: 'active', assigned_staff_name: 'Dr. Sarah Jenkins' },
        { id: 'c-2', business_id: bizId, name: 'OPD Desk 2', counter_number: 'C-02', status: 'active', assigned_staff_name: 'Nurse Michael Chang' },
        { id: 'c-3', business_id: bizId, name: 'Pediatric Desk 3', counter_number: 'C-03', status: 'paused', assigned_staff_name: 'Dr. Emily Watson' },
        { id: 'c-4', business_id: bizId, name: 'Cardiology Counter 4', counter_number: 'C-04', status: 'active', assigned_staff_name: 'Dr. Robert Bell' },
      ];
    }
    return data;
  },

  async createCounter(name: string, counterNumber: string, departmentId?: string, businessId?: string) {
    const bizId = await resolveBusinessId(businessId);
    const res = await supabase.rpc('create_counter', {
      p_business_id: bizId,
      p_department_id: departmentId || null,
      p_name: name,
      p_counter_number: counterNumber,
    });
    if (res.error) throw res.error;
    return res;
  },

  async updateCounterStatus(counterId: string, status: 'active' | 'paused' | 'inactive') {
    return await supabase
      .from('counters')
      .update({ status, updated_at: new Date().toISOString() })
      .eq('id', counterId);
  },

  // ================= STAFF & INVITATIONS =================
  async getStaffMembers(businessId?: string): Promise<StaffMember[]> {
    const bizId = await resolveBusinessId(businessId);
    const { data, error } = await supabase
      .from('business_members')
      .select('*, user_profiles(full_name, email)')
      .eq('business_id', bizId);

    if (error || !data || data.length === 0) {
      if (!IS_DEMO_FALLBACK) return [];
      return [
        { id: 'staff-1', user_id: 'u-1', business_id: bizId, role: 'owner', status: 'active', full_name: 'Dr. Sarah Jenkins', email: 's.jenkins@stjude.org', created_at: '2026-10-01' },
        { id: 'staff-2', user_id: 'u-2', business_id: bizId, role: 'manager', status: 'active', full_name: 'Nurse Michael Chang', email: 'm.chang@stjude.org', created_at: '2026-10-15' },
        { id: 'staff-3', user_id: 'u-3', business_id: bizId, role: 'staff', status: 'active', full_name: 'Dr. Emily Watson', email: 'e.watson@stjude.org', created_at: '2026-11-01' },
        { id: 'staff-4', user_id: 'u-4', business_id: bizId, role: 'staff', status: 'active', full_name: 'Dr. Robert Bell', email: 'r.bell@stjude.org', created_at: '2026-11-10' },
      ];
    }
    return data.map((d: any) => ({
      id: d.id,
      user_id: d.user_id,
      business_id: d.business_id,
      role: d.role,
      status: d.status,
      full_name: d.user_profiles?.full_name || 'Staff Member',
      email: d.user_profiles?.email || 'staff@hospital.org',
      created_at: d.created_at,
    }));
  },

  async inviteStaffMember(email: string, role: BusinessRole, businessId?: string) {
    const bizId = await resolveBusinessId(businessId);
    const res = await supabase.rpc('invite_business_member', {
      p_business_id: bizId,
      p_email: email,
      p_role: role,
    });
    if (res.error) throw res.error;
    return res;
  },

  async getPendingInvitations(businessId: string = CURRENT_BUSINESS_ID): Promise<BusinessInvitation[]> {
    const { data } = await supabase
      .from('business_invitations')
      .select('*')
      .eq('business_id', businessId)
      .is('accepted_at', null);

    return data || [];
  },

  // ================= QUEUES & TICKETS =================
  async getQueues(businessId?: string): Promise<QueueModel[]> {
    const bizId = await resolveBusinessId(businessId);
    const { data } = await supabase
      .from('queues')
      .select('*, departments(name), services(name)')
      .eq('business_id', bizId)
      .order('created_at');

    return (data || []).map((q: any) => ({
      ...q,
      department_name: q.departments?.name,
      service_name: q.services?.name,
    }));
  },

  async createQueue(
    departmentId: string,
    serviceId: string,
    queueName: string,
    prefix: string = 'A',
    businessId?: string
  ) {
    const bizId = await resolveBusinessId(businessId);
    const res = await supabase.rpc('create_queue', {
      p_business_id: bizId,
      p_department_id: departmentId,
      p_service_id: serviceId,
      p_queue_name: queueName,
      p_prefix: prefix,
    });
    if (res.error) throw res.error;
    return res;
  },

  async getActiveTickets(businessId?: string): Promise<QueueTicket[]> {
    const bizId = await resolveBusinessId(businessId);
    const { data, error } = await supabase
      .from('queue_tickets')
      .select('*, queues(queue_name), counters(name), user_profiles(full_name)')
      .eq('business_id', bizId)
      .in('status', ['waiting', 'called', 'serving'])
      .order('queue_position_number', { ascending: true });

    if (error || !data || data.length === 0) {
      if (!IS_DEMO_FALLBACK) return [];
      return [
        {
          id: 'tick-101',
          queue_id: 'q-1',
          business_id: bizId,
          customer_id: 'cust-1',
          ticket_number: 'A-012',
          queue_position_number: 1,
          status: 'called',
          estimated_wait_minutes: 0,
          counter_name: 'Triage Desk 1',
          service_name: 'Triage & Screening',
          customer_name: 'John D.',
          joined_at: new Date(Date.now() - 25 * 60000).toISOString(),
          called_at: new Date(Date.now() - 2 * 60000).toISOString(),
        },
        {
          id: 'tick-102',
          queue_id: 'q-1',
          business_id: bizId,
          customer_id: 'cust-2',
          ticket_number: 'A-013',
          queue_position_number: 2,
          status: 'waiting',
          estimated_wait_minutes: 10,
          service_name: 'Triage & Screening',
          customer_name: 'Elena R.',
          joined_at: new Date(Date.now() - 15 * 60000).toISOString(),
        },
        {
          id: 'tick-103',
          queue_id: 'q-1',
          business_id: bizId,
          customer_id: 'cust-3',
          ticket_number: 'A-014',
          queue_position_number: 3,
          status: 'waiting',
          estimated_wait_minutes: 25,
          service_name: 'Triage & Screening',
          customer_name: 'Marcus K.',
          joined_at: new Date(Date.now() - 8 * 60000).toISOString(),
        },
      ];
    }

    return data.map((t: any) => ({
      ...t,
      counter_name: t.counters?.name,
      queue_name: t.queues?.queue_name,
      customer_name: t.user_profiles?.full_name || 'Patient',
    }));
  },

  // ================= CONCURRENCY-SAFE RPC QUEUE ACTIONS =================
  async callNextCustomer(counterId: string, queueId: string, businessId?: string) {
    const bizId = await resolveBusinessId(businessId);
    const res = await supabase.rpc('call_next_customer', {
      p_business_id: bizId,
      p_counter_id: counterId,
      p_queue_id: queueId || null,
    });
    if (res.error) throw res.error;
    return res;
  },

  async startServing(ticketId: string) {
    return await supabase.rpc('start_serving', { p_ticket_id: ticketId });
  },

  async completeTicket(ticketId: string, notes?: string) {
    return await supabase.rpc('complete_ticket', { p_ticket_id: ticketId, p_notes: notes || null });
  },

  async skipTicket(ticketId: string, reason?: string) {
    return await supabase.rpc('skip_ticket', { p_ticket_id: ticketId, p_reason: reason || null });
  },

  async markNoShow(ticketId: string, reason?: string) {
    return await supabase.rpc('mark_no_show', { p_ticket_id: ticketId, p_reason: reason || null });
  },

  async cancelTicket(ticketId: string, reason?: string) {
    return await supabase.rpc('cancel_ticket', { p_ticket_id: ticketId, p_reason: reason || null });
  },

  // ================= STATISTICS & AUDIT =================
  async getQueueStatistics(businessId?: string): Promise<QueueStatistics> {
    const bizId = await resolveBusinessId(businessId);
    const { data, error } = await supabase.rpc('get_queue_statistics', {
      p_business_id: bizId,
    });

    if (error || !data) {
      if (!IS_DEMO_FALLBACK) {
        return {
          total_tickets_today: 0,
          waiting_customers: 0,
          currently_serving: 0,
          completed_tickets: 0,
          cancelled_tickets: 0,
          average_wait_minutes: 0,
          average_service_minutes: 0,
        };
      }
      return {
        total_tickets_today: 48,
        waiting_customers: 6,
        currently_serving: 3,
        completed_tickets: 37,
        cancelled_tickets: 2,
        average_wait_minutes: 14.5,
        average_service_minutes: 12.0,
      };
    }
    return data as QueueStatistics;
  },

  async getHospitalAnalyticsBreakdown(businessId?: string, days: number = 7): Promise<{
    daily_volume: Array<{ day: string; total: number; completed: number; cancelled: number }>;
    department_breakdown: Array<{ name: string; value: number }>;
  }> {
    const bizId = await resolveBusinessId(businessId);
    const { data, error } = await supabase.rpc('get_hospital_analytics_breakdown', {
      p_business_id: bizId,
      p_days: days,
    });
    if (error || !data) {
      return { daily_volume: [], department_breakdown: [] };
    }
    return data as {
      daily_volume: Array<{ day: string; total: number; completed: number; cancelled: number }>;
      department_breakdown: Array<{ name: string; value: number }>;
    };
  },

  async getAuditLogs(businessId: string = CURRENT_BUSINESS_ID): Promise<AuditLog[]> {
    const { data } = await supabase
      .from('audit_logs')
      .select('*, user_profiles(full_name)')
      .eq('business_id', businessId)
      .order('created_at', { ascending: false })
      .limit(50);

    return (data || []).map((l: any) => ({
      ...l,
      actor_name: l.user_profiles?.full_name || 'System Operator',
    }));
  },

  // ================= NOTIFICATIONS =================
  async getNotifications(businessId?: string): Promise<DashboardNotification[]> {
    const bizId = await resolveBusinessId(businessId);
    const { data, error } = await supabase
      .from('notifications')
      .select('*')
      .eq('business_id', bizId)
      .order('created_at', { ascending: false })
      .limit(30);

    if (error || !data || data.length === 0) {
      if (!IS_DEMO_FALLBACK) return [];
      return [
        {
          id: 'notif-1',
          user_id: 'staff-1',
          business_id: bizId,
          title: 'Queue Congestion Alert',
          body: 'General Outpatient (OPD) waiting time exceeded 25 minutes (12 patients waiting).',
          notification_type: 'queue_delayed',
          delivery_status: 'delivered',
          is_read: false,
          priority: 'high',
          created_at: new Date(Date.now() - 4 * 60000).toISOString(),
        },
        {
          id: 'notif-2',
          user_id: 'staff-1',
          business_id: bizId,
          title: 'New Queue Join — A-014',
          body: 'Marcus K. joined Triage & Screening at position #3.',
          notification_type: 'ticket_created',
          delivery_status: 'delivered',
          is_read: false,
          priority: 'normal',
          created_at: new Date(Date.now() - 8 * 60000).toISOString(),
        },
        {
          id: 'notif-3',
          user_id: 'staff-1',
          business_id: bizId,
          title: 'Counter Triage Desk 1 Active',
          body: 'Dr. Sarah Jenkins opened Triage Desk 1 for morning shift.',
          notification_type: 'queue_resumed',
          delivery_status: 'delivered',
          is_read: true,
          priority: 'low',
          created_at: new Date(Date.now() - 45 * 60000).toISOString(),
        },
      ];
    }

    return data as DashboardNotification[];
  },

  async markNotificationRead(notificationId: string) {
    return await supabase.rpc('mark_notification_read', {
      p_notification_id: notificationId,
    });
  },

  async markAllNotificationsRead() {
    return await supabase.rpc('mark_all_notifications_read');
  },
};
