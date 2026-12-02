export type VerificationStatus = 'pending' | 'under_review' | 'verified' | 'rejected' | 'suspended';

export interface PlatformOverviewStats {
  total_hospitals: number;
  verified_hospitals: number;
  pending_verifications: number;
  rejected_hospitals: number;
  suspended_hospitals: number;
  active_businesses: number;
  total_customers: number;
  total_hospital_owners: number;
  total_hospital_staff: number;
  total_tickets: number;
  tickets_today: number;
  active_queues: number;
  completed_tickets: number;
}

export interface HospitalRecord {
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
  verification_status: VerificationStatus;
  is_active: boolean;
  created_at: string;
  owner_name?: string;
  owner_email?: string;
  departments_count?: number;
  services_count?: number;
  counters_count?: number;
  active_queues_count?: number;
  total_tickets_count?: number;
}

export interface VerificationChecklist {
  registration_certificate: boolean;
  operating_license: boolean;
  official_address: boolean;
  authorized_representative: boolean;
  official_contact: boolean;
  supporting_documents: boolean;
}

export interface VerificationRequest {
  id: string;
  business_id: string;
  business_name?: string;
  city?: string;
  country?: string;
  status: VerificationStatus;
  checklist: VerificationChecklist;
  submitted_at: string;
  reviewed_at?: string;
  review_notes?: string;
  rejection_reason?: string;
}

export interface VerificationDocument {
  id: string;
  business_id: string;
  document_type: string;
  storage_bucket: string;
  storage_path: string;
  file_name: string;
  mime_type: string;
  file_size_bytes: number;
  version: number;
  review_status: 'pending' | 'approved' | 'rejected' | 'needs_update';
  created_at: string;
}

export interface PlatformUser {
  id: string;
  user_id: string;
  full_name: string;
  email: string;
  phone?: string;
  is_suspended: boolean;
  suspended_reason?: string;
  suspended_at?: string;
  created_at: string;
  memberships?: Array<{ business_name: string; role: string }>;
}

export interface PlatformAdminRecord {
  id: string;
  user_id: string;
  is_active: boolean;
  granted_by?: string;
  created_at: string;
  full_name?: string;
  email?: string;
}

export interface AuditLogEntry {
  id: string;
  business_id?: string;
  actor_user_id?: string;
  action: string;
  entity_type: string;
  entity_id?: string;
  metadata: Record<string, unknown>;
  created_at: string;
  actor_name?: string;
  business_name?: string;
}

export interface PlatformNotification {
  id: string;
  user_id: string;
  business_id?: string;
  title: string;
  body: string;
  notification_type: string;
  is_read: boolean;
  priority: 'low' | 'normal' | 'high' | 'urgent';
  created_at: string;
}

export interface PlatformSettings {
  id: number;
  maintenance_mode: boolean;
  allow_customer_registration: boolean;
  allow_hospital_registration: boolean;
  supported_business_categories: string[];
  supported_countries: string[];
  verification_requirements: {
    require_registration_certificate: boolean;
    require_operating_license: boolean;
    require_official_address: boolean;
    require_authorized_representative: boolean;
    require_official_contact: boolean;
  };
  notification_defaults: {
    enable_push: boolean;
    enable_email: boolean;
    enable_sms: boolean;
  };
  platform_contact_email: string;
  platform_contact_phone?: string;
  updated_at?: string;
}
