// Edge Function: dispatch-notification
// Triggered via database webhook or server-side call when ticket state changes
import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { corsHeaders } from '../_shared/cors.ts';
import { createAdminClient } from '../_shared/supabaseClient.ts';

interface NotificationPayload {
  notification_id: string;
  user_id: string;
  title: string;
  body: string;
  ticket_id?: string;
  notification_type: string;
}

serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseAdmin = createAdminClient();
    const payload: NotificationPayload = await req.json();

    if (!payload.user_id || !payload.title || !payload.body) {
      return new Response(
        JSON.stringify({ error: 'Missing required parameters (user_id, title, body)' }),
        { status: 400, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      );
    }

    // Retrieve active device tokens for the target user
    const { data: tokens, error: tokenError } = await supabaseAdmin
      .from('device_tokens')
      .select('device_token, platform')
      .eq('user_id', payload.user_id)
      .eq('is_active', true);

    if (tokenError) {
      throw tokenError;
    }

    const fcmServerKey = Deno.env.get('FCM_SERVER_KEY');
    let dispatchSuccess = false;

    if (tokens && tokens.length > 0 && fcmServerKey) {
      for (const tokenRecord of tokens) {
        // Dispatch to FCM HTTP v1 / Legacy endpoint
        const fcmResponse = await fetch('https://fcm.googleapis.com/fcm/send', {
          method: 'POST',
          headers: {
            'Authorization': `key=${fcmServerKey}`,
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            to: tokenRecord.device_token,
            notification: {
              title: payload.title,
              body: payload.body,
            },
            data: {
              ticket_id: payload.ticket_id,
              notification_type: payload.notification_type,
            },
          }),
        });

        if (fcmResponse.ok) {
          dispatchSuccess = true;
        }
      }
    }

    // Update delivery status in database
    if (payload.notification_id) {
      await supabaseAdmin
        .from('notifications')
        .update({
          delivery_status: dispatchSuccess ? 'delivered' : 'sent',
          sent_at: new Date().toISOString(),
        })
        .eq('id', payload.notification_id);
    }

    return new Response(
      JSON.stringify({ success: true, delivered_to_tokens: tokens?.length ?? 0 }),
      { status: 200, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: (error as Error).message }),
      { status: 500, headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    );
  }
});
