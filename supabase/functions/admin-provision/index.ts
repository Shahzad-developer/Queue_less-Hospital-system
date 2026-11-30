// Edge Function: admin-provision
// Privileged administrative handler for verifying hospitals and managing tenant lifecycles
import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { corsHeaders } from '../_shared/cors.ts';
import { createAdminClient } from '../_shared/supabaseClient.ts';

serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const authHeader = req.headers.get('Authorization');
    if (!authHeader) {
      return new Response(JSON.stringify({ error: 'Missing authorization header' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const supabaseAdmin = createAdminClient();
    
    // Verify caller is a Platform Admin
    const token = authHeader.replace('Bearer ', '');
    const { data: { user }, error: authError } = await supabaseAdmin.auth.getUser(token);

    if (authError || !user) {
      return new Response(JSON.stringify({ error: 'Invalid auth token' }), {
        status: 401,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const { data: adminRecord } = await supabaseAdmin
      .from('platform_admins')
      .select('id')
      .eq('user_id', user.id)
      .eq('is_active', true)
      .maybeSingle();

    if (!adminRecord) {
      return new Response(JSON.stringify({ error: 'Access denied: caller is not a verified platform admin' }), {
        status: 403,
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      });
    }

    const { action, business_id, status } = await req.json();

    if (action === 'set_verification_status' && business_id && status) {
      const { data, error } = await supabaseAdmin
        .from('businesses')
        .update({ verification_status: status, updated_at: new Date().toISOString() })
        .eq('id', business_id)
        .select()
        .single();

      if (error) throw error;

      await supabaseAdmin.from('audit_logs').insert({
        business_id,
        actor_user_id: user.id,
        action: 'admin_verification_update',
        entity_type: 'business',
        entity_id: business_id,
        metadata: { status },
      });

      return new Response(JSON.stringify({ success: true, business: data }), {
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
