// Edge Function: admin-provision
// Privileged Super Admin server-side gateway for:
// 1. Hospital KYC verification decisions (under_review, verified, rejected, suspended)
// 2. Private verification document signed URL generation (with audit logging)
// 3. User account suspension / restoration (preserving historical records)
// 4. Platform administrator provisioning & revocation (with last-admin protection)
// 5. Global platform settings updates

import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { corsHeaders } from '../_shared/cors.ts';
import { createAdminClient } from '../_shared/supabaseClient.ts';

serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const authHeader = req.headers.get('Authorization');
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return new Response(JSON.stringify({ error: 'Missing or invalid authorization header' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const supabaseAdmin = createAdminClient();
    const token = authHeader.replace('Bearer ', '');

    // Verify caller JWT server-side
    const { data: { user }, error: authError } = await supabaseAdmin.auth.getUser(token);
    if (authError || !user) {
      return new Response(JSON.stringify({ error: 'Invalid or expired auth token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // Verify caller is an active Platform Administrator
    const { data: adminRecord } = await supabaseAdmin
      .from('platform_admins')
      .select('id')
      .eq('user_id', user.id)
      .eq('is_active', true)
      .maybeSingle();

    if (!adminRecord) {
      return new Response(JSON.stringify({ error: 'Forbidden: caller is not an active platform administrator' }), {
        status: 403,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const body = await req.json();
    const { action } = body;

    // 1. Hospital Verification Decision
    if (action === 'set_verification_status') {
      const { business_id, status, notes, checklist } = body;
      if (!business_id || !status) {
        return new Response(JSON.stringify({ error: 'business_id and status are required' }), {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }

      if (status === 'rejected' && (!notes || !String(notes).trim())) {
        return new Response(JSON.stringify({ error: 'Rejection reason is required' }), {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }

      const { data: biz, error: bizErr } = await supabaseAdmin
        .from('businesses')
        .select('id, name, verification_status')
        .eq('id', business_id)
        .single();

      if (bizErr || !biz) {
        return new Response(JSON.stringify({ error: 'Hospital not found' }), {
          status: 404,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }

      const isActive = status === 'verified' ? true : ['suspended', 'rejected'].includes(status) ? false : undefined;
      const updatePayload: Record<string, unknown> = {
        verification_status: status,
        updated_at: new Date().toISOString(),
      };
      if (isActive !== undefined) updatePayload.is_active = isActive;

      const { data: updatedBiz, error: updateErr } = await supabaseAdmin
        .from('businesses')
        .update(updatePayload)
        .eq('id', business_id)
        .select()
        .single();

      if (updateErr) throw updateErr;

      // Record immutable review & audit log
      await supabaseAdmin.from('verification_reviews').insert({
        business_id,
        reviewer_user_id: user.id,
        previous_status: biz.verification_status,
        new_status: status,
        notes: notes || null,
        checklist_snapshot: checklist || {},
      });

      await supabaseAdmin.from('audit_logs').insert({
        business_id,
        actor_user_id: user.id,
        action: `hospital_verification_${status}`,
        entity_type: 'business',
        entity_id: business_id,
        metadata: { previous_status: biz.verification_status, new_status: status, notes },
      });

      return new Response(JSON.stringify({ success: true, business: updatedBiz }), {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // 2. Signed URL for Private Verification Document
    if (action === 'get_document_signed_url') {
      const { document_id } = body;
      if (!document_id) {
        return new Response(JSON.stringify({ error: 'document_id is required' }), {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }

      const { data: doc, error: docErr } = await supabaseAdmin
        .from('verification_documents')
        .select('*')
        .eq('id', document_id)
        .single();

      if (docErr || !doc) {
        return new Response(JSON.stringify({ error: 'Verification document not found' }), {
          status: 404,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }

      const { data: signedData, error: signErr } = await supabaseAdmin.storage
        .from(doc.storage_bucket)
        .createSignedUrl(doc.storage_path, 300); // 5 minutes TTL

      if (signErr) throw signErr;

      // Audit document access
      await supabaseAdmin.from('audit_logs').insert({
        business_id: doc.business_id,
        actor_user_id: user.id,
        action: 'verification_document_accessed',
        entity_type: 'verification_document',
        entity_id: doc.id,
        metadata: { file_name: doc.file_name, document_type: doc.document_type },
      });

      return new Response(JSON.stringify({ success: true, signed_url: signedData.signedUrl, expires_in: 300 }), {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // 3. User Account Suspension / Restoration
    if (action === 'toggle_user_suspension') {
      const { target_user_id, suspend, reason } = body;
      if (!target_user_id || typeof suspend !== 'boolean') {
        return new Response(JSON.stringify({ error: 'target_user_id and suspend boolean are required' }), {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }

      if (target_user_id === user.id && suspend) {
        return new Response(JSON.stringify({ error: 'Administrators cannot suspend themselves' }), {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }

      const { error: suspErr } = await supabaseAdmin
        .from('user_profiles')
        .update({
          is_suspended: suspend,
          suspended_reason: suspend ? reason || 'Administrative action' : null,
          suspended_at: suspend ? new Date().toISOString() : null,
          updated_at: new Date().toISOString(),
        })
        .eq('user_id', target_user_id);

      if (suspErr) throw suspErr;

      await supabaseAdmin.from('audit_logs').insert({
        actor_user_id: user.id,
        action: suspend ? 'user_suspended' : 'user_restored',
        entity_type: 'user_profile',
        entity_id: target_user_id,
        metadata: { reason: reason || null },
      });

      return new Response(JSON.stringify({ success: true }), {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    // 4. Platform Administrator Provisioning / Revocation (Last Admin Guard)
    if (action === 'manage_platform_admin') {
      const { target_user_id, grant } = body;
      if (!target_user_id || typeof grant !== 'boolean') {
        return new Response(JSON.stringify({ error: 'target_user_id and grant boolean are required' }), {
          status: 400,
          headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        });
      }

      if (!grant) {
        if (target_user_id === user.id) {
          return new Response(JSON.stringify({ error: 'Self-revocation of admin access is forbidden' }), {
            status: 400,
            headers: { ...corsHeaders, 'Content-Type': 'application/json' },
          });
        }

        const { count } = await supabaseAdmin
          .from('platform_admins')
          .select('id', { count: 'exact', head: true })
          .eq('is_active', true);

        if ((count ?? 0) <= 1) {
          return new Response(JSON.stringify({ error: 'Cannot revoke the last active platform administrator' }), {
            status: 409,
            headers: { ...corsHeaders, 'Content-Type': 'application/json' },
          });
        }

        await supabaseAdmin
          .from('platform_admins')
          .update({ is_active: false })
          .eq('user_id', target_user_id);
      } else {
        await supabaseAdmin.from('platform_admins').upsert(
          { user_id: target_user_id, is_active: true, granted_by: user.id },
          { onConflict: 'user_id' }
        );
      }

      await supabaseAdmin.from('audit_logs').insert({
        actor_user_id: user.id,
        action: grant ? 'platform_admin_granted' : 'platform_admin_revoked',
        entity_type: 'platform_admin',
        entity_id: target_user_id,
        metadata: { target_user_id, grant },
      });

      return new Response(JSON.stringify({ success: true }), {
        status: 200,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    return new Response(JSON.stringify({ error: 'Unsupported administrative action' }), {
      status: 400,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (err) {
    return new Response(JSON.stringify({ error: (err as Error).message }), {
      status: 500,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
