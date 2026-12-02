export type BusinessRole = 'owner' | 'manager' | 'staff';

export interface Business {
  id: string;
  name: string;
  slug: string;
  business_type: string;
  address: string;
  city?: string;
  country?: string;
  latitude: number;
  longitude: number;
  phone?: string;
  email?: string;
  website?: string;
  logo_url?: string;
  timezone: string;
  verification_status: 'pending' | 'verified' | 'rejected' | 'suspended';
  is_active: boolean;
}

export interface Department {
  id: string;
  business_id: string;
  name: string;
  description?: string;
  is_active: boolean;
  services_count?: number;
}

export interface Service {
  id: string;
  department_id: string;
  business_id: string;
  name: string;
  description?: string;
  estimated_service_minutes: number;
  is_active: boolean;
  department_name?: string;
}

export interface Counter {
  id: string;
  business_id: string;
  department_id?: string;
  name: string;
  counter_number: string;
  status: 'active' | 'inactive' | 'paused';
  assigned_staff_id?: string;
  assigned_staff_name?: string;
}

export interface StaffMember {
  id: string;
  user_id: string;
  business_id: string;
  role: BusinessRole;
  status: 'active' | 'suspended' | 'inactive';
  email?: string;
  full_name?: string;
  created_at: string;
}

export interface BusinessInvitation {
  id: string;
  business_id: string;
  invited_email: string;
  role: BusinessRole;
  expires_at: string;
  accepted_at?: string;
  created_at: string;
}

export type TicketStatus =
  | 'waiting'
  | 'called'
  | 'serving'
  | 'completed'
  | 'cancelled'
  | 'skipped'
  | 'no_show';

export interface QueueTicket {
  id: string;
  queue_id: string;
  business_id: string;
  customer_id: string;
  ticket_number: string;
  queue_position_number: number;
  status: TicketStatus;
  estimated_wait_minutes: number;
  counter_id?: string;
  served_by_user_id?: string;
  joined_at: string;
  called_at?: string;
  serving_started_at?: string;
  completed_at?: string;
  cancelled_at?: string;
  counter_name?: string;
  service_name?: string;
  department_name?: string;
  customer_name?: string;
}

export interface QueueModel {
  id: string;
  business_id: string;
  department_id: string;
  service_id: string;
  counter_id?: string;
  queue_date: string;
  queue_name: string;
  prefix: string;
  current_ticket_number: number;
  daily_counter: number;
  average_service_minutes: number;
  status: 'active' | 'paused' | 'closed';
  department_name?: string;
  service_name?: string;
}

export interface QueueStatistics {
  total_tickets_today: number;
  waiting_customers: number;
  currently_serving: number;
  completed_tickets: number;
  cancelled_tickets: number;
  average_wait_minutes: number;
  average_service_minutes: number;
}

export interface AuditLog {
  id: string;
  business_id?: string;
  actor_user_id?: string;
  action: string;
  entity_type: string;
  entity_id?: string;
  metadata: Record<string, unknown>;
  created_at: string;
  actor_name?: string;
}

export type NotificationPriority = 'low' | 'normal' | 'high' | 'urgent';

export interface DashboardNotification {
  id: string;
  user_id: string;
  business_id?: string;
  ticket_id?: string;
  title: string;
  body: string;
  notification_type: string;
  delivery_status: string;
  is_read: boolean;
  read_at?: string;
  priority: NotificationPriority;
  metadata?: Record<string, unknown>;
  created_at: string;
}
