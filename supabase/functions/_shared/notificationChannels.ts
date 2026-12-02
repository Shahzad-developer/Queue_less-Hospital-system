// Provider-independent notification channel abstraction
// Prepares QueueLess for future Email (SendGrid/SES/Resend) & SMS (Twilio/MessageBird)
// without coupling business logic to any paid external vendor.

export type NotificationChannelType = 'push' | 'in_app' | 'email' | 'sms';

export interface ChannelDispatchRequest {
  notificationId: string;
  userId: string;
  recipientAddress?: string; // email or E.164 phone number
  title: string;
  body: string;
  templateKey?: string;
  templateVariables?: Record<string, string | number>;
  priority?: 'low' | 'normal' | 'high' | 'urgent';
}

export interface ChannelDispatchResult {
  channel: NotificationChannelType;
  provider: string;
  status: 'sent' | 'queued' | 'failed' | 'unconfigured';
  externalMessageId?: string;
  errorMessage?: string;
}

export interface NotificationChannelProvider {
  readonly channel: NotificationChannelType;
  readonly providerName: string;
  isConfigured(): boolean;
  send(request: ChannelDispatchRequest): Promise<ChannelDispatchResult>;
}

/**
 * Placeholder Email Channel Adapter (configured via EMAIL_PROVIDER_API_KEY secret)
 */
export class EmailChannelAdapter implements NotificationChannelProvider {
  readonly channel: NotificationChannelType = 'email';
  readonly providerName = 'smtp_or_api_provider';

  isConfigured(): boolean {
    return Boolean(Deno.env.get('EMAIL_PROVIDER_API_KEY'));
  }

  async send(request: ChannelDispatchRequest): Promise<ChannelDispatchResult> {
    if (!this.isConfigured()) {
      return {
        channel: this.channel,
        provider: this.providerName,
        status: 'unconfigured',
        errorMessage: 'Email provider credentials not configured in Supabase Secrets.',
      };
    }

    // Future provider integration hook (Resend / SendGrid / AWS SES)
    return {
      channel: this.channel,
      provider: this.providerName,
      status: 'queued',
    };
  }
}

/**
 * Placeholder SMS Channel Adapter (configured via SMS_PROVIDER_API_KEY secret)
 */
export class SmsChannelAdapter implements NotificationChannelProvider {
  readonly channel: NotificationChannelType = 'sms';
  readonly providerName = 'sms_gateway_provider';

  isConfigured(): boolean {
    return Boolean(Deno.env.get('SMS_PROVIDER_API_KEY'));
  }

  async send(request: ChannelDispatchRequest): Promise<ChannelDispatchResult> {
    if (!this.isConfigured()) {
      return {
        channel: this.channel,
        provider: this.providerName,
        status: 'unconfigured',
        errorMessage: 'SMS provider credentials not configured in Supabase Secrets.',
      };
    }

    // Future provider integration hook (Twilio / Vonage)
    return {
      channel: this.channel,
      provider: this.providerName,
      status: 'queued',
    };
  }
}
