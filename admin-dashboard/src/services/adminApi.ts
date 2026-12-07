import { supabase } from './supabase';
import {
  PlatformOverviewStats,
  HospitalRecord,
  VerificationRequest,
  VerificationDocument,
  VerificationStatus,
  VerificationChecklist,
  PlatformUser,
  PlatformAdminRecord,
  AuditLogEntry,
  PlatformNotification,
  PlatformSettings,
} from '../types';

export const adminApi = {
  // ================= AUTH & SESSION =================
  async signInAdmin(email: string, password: string) {
    const { data, error } = await supabase.auth.signInWithPassword({ email, password });
    if (error) throw error;

    // Verify server-side platform_admins membership
    const { data: adminRow, error: adminErr } = await supabase
      .from('platform_admins')
      .select('id, is_active')
      .eq('user_id', data.user.id)
      .eq('is_active', true)
      .maybeSingle();

    if (adminErr || !adminRow) {
      await supabase.auth.signOut();
      throw new Error('Unauthorized: Account is not an active Platform Administrator.');
    }
    return data.user;
  },

  async signOut() {
    await supabase.auth.signOut();
  },

  async verifyAdminSession() {
    const { data: { session } } = await supabase.auth.getSession();
    if (!session?.user) return null;

    const { data: adminRow } = await supabase
      .from('platform_admins')
      .select('id, is_active')
      .eq('user_id', session.user.id)
      .eq('is_active', true)
      .maybeSingle();

    return adminRow ? session.user : null;
  },

  // ================= OVERVIEW STATS =================
  async getPlatformOverviewStats(startDate?: string, endDate?: string): Promise<PlatformOverviewStats> {
    const { data, error } = await supabase.rpc('get_platform_overview_stats', {
      p_start_date: startDate || new Date(Date.now() - 30 * 86400000).toISOString(),
      p_end_date: endDate || new Date().toISOString(),
    });

    if (error || !data) {
      return {
        total_hospitals: 0,
        verified_hospitals: 0,
        pending_verifications: 0,
        rejected_hospitals: 0,
        suspended_hospitals: 0,
        active_businesses: 0,
        total_customers: 0,
        total_hospital_owners: 0,
        total_hospital_staff: 0,
        total_tickets: 0,
        tickets_today: 0,
        active_queues: 0,
        completed_tickets: 0,
      };
    }

    return data as PlatformOverviewStats;
  },

  // ================= HOSPITALS =================
  async getHospitals(): Promise<HospitalRecord[]> {
    const { data, error } = await supabase
      .from('businesses')
      .select('*')
      .order('created_at', { ascending: false });

    if (error || !data) return [];
    return data as HospitalRecord[];
  },

  async registerHospitalFromDiscovery(input: {
    name: string;
    address: string;
    city?: string;
    country?: string;
    latitude: number;
    longitude: number;
    phone?: string;
    website?: string;
  }) {
    const baseSlug = input.name
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/^-|-$/g, '') || 'hospital';
    const uniqueSlug = `${baseSlug}-${Date.now().toString(36)}`;

    const { data: businessId, error } = await supabase.rpc('create_business', {
      p_name: input.name,
      p_slug: uniqueSlug,
      p_business_type: 'hospital',
      p_address: input.address,
      p_latitude: input.latitude,
      p_longitude: input.longitude,
      p_phone: input.phone || null,
      p_email: null,
      p_website: input.website || null,
      p_timezone: 'UTC',
    });
    if (error) throw error;

    if (input.city || input.country) {
      await supabase
        .from('businesses')
        .update({ city: input.city || null, country: input.country || null })
        .eq('id', businessId);
    }

    // Create initial pending KYC verification request (never auto-verified)
    await supabase.from('hospital_verification_requests').insert({
      business_id: businessId,
      status: 'pending',
    });

    // Seed starter clinical departments, services, and reception counter
    try {
      const { data: opdDeptId } = await supabase.rpc('create_department', {
        p_business_id: businessId,
        p_name: 'General Outpatient (OPD)',
        p_description: 'Primary consultations and follow-ups',
      });
      const { data: erDeptId } = await supabase.rpc('create_department', {
        p_business_id: businessId,
        p_name: 'Emergency & Triage',
        p_description: 'Urgent medical screening and care',
      });

      if (opdDeptId) {
        await supabase.rpc('create_service', {
          p_business_id: businessId,
          p_department_id: opdDeptId,
          p_name: 'General Consultation',
          p_description: 'Doctor outpatient visit',
          p_estimated_service_minutes: 15,
        });
        await supabase.rpc('create_counter', {
          p_business_id: businessId,
          p_department_id: opdDeptId,
          p_name: 'OPD Reception Desk 1',
          p_counter_number: 'C-01',
        });
      }
      if (erDeptId) {
        await supabase.rpc('create_service', {
          p_business_id: businessId,
          p_department_id: erDeptId,
          p_name: 'Triage & Screening',
          p_description: 'Initial vital signs and priority screening',
          p_estimated_service_minutes: 10,
        });
      }
    } catch {
      // Non-fatal: hospital admin can also configure departments/services manually
    }

    return businessId as string;
  },

  async getHospitalDetails(businessId: string) {
    const [bizRes, membersRes, deptsRes, svcsRes, countersRes, queuesRes, ticketsRes] = await Promise.all([
      supabase.from('businesses').select('*').eq('id', businessId).single(),
      supabase.from('business_members').select('*, user_profiles(full_name, email)').eq('business_id', businessId),
      supabase.from('departments').select('*').eq('business_id', businessId),
      supabase.from('services').select('*').eq('business_id', businessId),
      supabase.from('counters').select('*').eq('business_id', businessId),
      supabase.from('queues').select('*').eq('business_id', businessId),
      supabase.from('queue_tickets').select('id, status, created_at').eq('business_id', businessId),
    ]);

    return {
      hospital: bizRes.data as HospitalRecord | null,
      members: membersRes.data || [],
      departments: deptsRes.data || [],
      services: svcsRes.data || [],
      counters: countersRes.data || [],
      queues: queuesRes.data || [],
      tickets: ticketsRes.data || [],
    };
  },

  // ================= KYC VERIFICATION & DOCUMENTS =================
  async getVerificationRequests(): Promise<VerificationRequest[]> {
    const { data, error } = await supabase
      .from('hospital_verification_requests')
      .select('*, businesses(name, city, country)')
      .order('submitted_at', { ascending: false });

    if (error || !data) return [];
    return data.map((r: any) => ({
      ...r,
      business_name: r.businesses?.name || 'Registered Hospital',
      city: r.businesses?.city,
      country: r.businesses?.country,
    }));
  },

  async getVerificationDocuments(businessId: string): Promise<VerificationDocument[]> {
    const { data, error } = await supabase
      .from('verification_documents')
      .select('*')
      .eq('business_id', businessId)
      .order('created_at', { ascending: false });

    if (error || !data) return [];
    return data as VerificationDocument[];
  },

  async getDocumentSignedUrl(documentId: string): Promise<string> {
    const { data: { session } } = await supabase.auth.getSession();
    const { data, error } = await supabase.functions.invoke('admin-provision', {
      body: { action: 'get_document_signed_url', document_id: documentId },
      headers: session?.access_token ? { Authorization: `Bearer ${session.access_token}` } : undefined,
    });
    if (error || !data?.signed_url) {
      throw new Error(error?.message || 'Failed to generate secure document signed URL.');
    }
    return data.signed_url;
  },

  async reviewHospitalVerification(
    businessId: string,
    newStatus: VerificationStatus,
    notes?: string,
    checklist?: VerificationChecklist
  ) {
    const { data, error } = await supabase.rpc('review_hospital_verification', {
      p_business_id: businessId,
      p_new_status: newStatus,
      p_notes: notes || null,
      p_checklist: checklist || null,
    });
    if (error) throw error;
    return data;
  },

  // ================= USERS =================
  async getUsers(): Promise<PlatformUser[]> {
    const { data, error } = await supabase
      .from('user_profiles')
      .select('*')
      .order('created_at', { ascending: false })
      .limit(200);

    if (error || !data) return [];
    return data as PlatformUser[];
  },

  async toggleUserSuspension(targetUserId: string, suspend: boolean, reason?: string) {
    const { data, error } = await supabase.rpc('admin_toggle_user_suspension', {
      p_target_user_id: targetUserId,
      p_suspend: suspend,
      p_reason: reason || null,
    });
    if (error) throw error;
    return data;
  },

  // ================= PLATFORM ADMINISTRATORS =================
  async getPlatformAdmins(): Promise<PlatformAdminRecord[]> {
    const { data, error } = await supabase
      .from('platform_admins')
      .select('*, user_profiles(full_name, email)')
      .order('created_at', { ascending: true });

    if (error || !data) return [];
    return data.map((a: any) => ({
      ...a,
      full_name: a.user_profiles?.full_name || 'Platform Admin',
      email: a.user_profiles?.email || a.user_id,
    }));
  },

  async managePlatformAdmin(targetUserId: string, grant: boolean) {
    const { data, error } = await supabase.rpc('admin_manage_platform_admin', {
      p_target_user_id: targetUserId,
      p_grant: grant,
    });
    if (error) throw error;
    return data;
  },

  // ================= AUDIT LOGS =================
  async getAuditLogs(): Promise<AuditLogEntry[]> {
    const { data, error } = await supabase
      .from('audit_logs')
      .select('*, user_profiles(full_name), businesses(name)')
      .order('created_at', { ascending: false })
      .limit(100);

    if (error || !data) return [];
    return data.map((l: any) => ({
      ...l,
      actor_name: l.user_profiles?.full_name || 'System / Admin',
      business_name: l.businesses?.name,
    }));
  },

  // ================= NOTIFICATIONS =================
  async getPlatformNotifications(): Promise<PlatformNotification[]> {
    const { data: { session } } = await supabase.auth.getSession();
    if (!session?.user) return [];

    const { data, error } = await supabase
      .from('notifications')
      .select('*')
      .eq('user_id', session.user.id)
      .order('created_at', { ascending: false })
      .limit(50);

    if (error || !data) return [];
    return data as PlatformNotification[];
  },

  async markNotificationRead(notificationId: string) {
    return await supabase.rpc('mark_notification_read', { p_notification_id: notificationId });
  },

  async markAllNotificationsRead() {
    return await supabase.rpc('mark_all_notifications_read');
  },

  // ================= PLATFORM SETTINGS =================
  async getPlatformSettings(): Promise<PlatformSettings | null> {
    const { data, error } = await supabase
      .from('platform_settings')
      .select('*')
      .eq('id', 1)
      .maybeSingle();

    if (error || !data) return null;
    return data as PlatformSettings;
  },

  async updatePlatformSettings(settings: Partial<PlatformSettings>) {
    const { data, error } = await supabase.rpc('update_platform_settings', {
      p_settings: settings,
    });
    if (error) throw error;
    return data as PlatformSettings;
  },
};
