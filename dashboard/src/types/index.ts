export interface Business {
  id: string;
  name: string;
  slug: string;
  category: string;
  address: string;
  is_verified: boolean;
  is_active: boolean;
}

export interface Department {
  id: string;
  business_id: string;
  name: string;
  description?: string;
  is_active: boolean;
}

export interface Service {
  id: string;
  department_id: string;
  business_id: string;
  name: string;
  description?: string;
  estimated_duration_minutes: number;
  is_active: boolean;
}

export interface Counter {
  id: string;
  business_id: string;
  department_id?: string;
  name: string;
  counter_code: string;
  is_active: boolean;
}

export interface StaffMember {
  id: string;
  user_id: string;
  business_id: string;
  role: 'owner' | 'manager' | 'staff';
  is_active: boolean;
  email?: string;
  full_name?: string;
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
  user_id: string;
  counter_id?: string;
  ticket_number: string;
  sequence_number: number;
  status: TicketStatus;
  created_at: string;
  called_at?: string;
  serving_started_at?: string;
  completed_at?: string;
}
