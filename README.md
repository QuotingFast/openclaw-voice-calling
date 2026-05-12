# OpenClaw Voice Calling Integration

AI voice calling system that allows Tom to call and speak with Mike (AI assistant) using Twilio integration with OpenClaw.

## Features

- **Voice Conversations**: Call and speak with AI assistant through phone
- **Twilio Integration**: Uses Twilio for voice routing and telephony
- **OpenClaw Plugin**: Integrated with OpenClaw voice-call plugin
- **Real-time Communication**: Live voice interaction with AI

## Setup

### Prerequisites

- OpenClaw installed and configured
- Twilio account with phone numbers
- Cloudflare tunnel for public webhook access

### Configuration

1. **Install voice-call plugin**:
```bash
openclaw plugins install @openclaw/voice-call
```

2. **Configure OpenClaw** (add to `openclaw.json`):
```json
{
  "plugins": {
    "entries": {
      "voice-call": {
        "enabled": true,
        "config": {
          "enabled": true,
          "provider": "twilio",
          "fromNumber": "+12393504133",
          "toNumber": "+19547905093",
          "publicUrl": "https://your-tunnel.trycloudflare.com",
          "inboundPolicy": "allowlist",
          "allowFrom": ["+19547905093"],
          "inboundGreeting": "Hey Tom! Mike here. What's up?",
          "store": "/Users/tomfuselier/.openclaw/voice-calls/calls.jsonl",
          "skipSignatureVerification": true,
          "twilio": {
            "accountSid": "YOUR_TWILIO_ACCOUNT_SID",
            "authToken": "TWILIO_AUTH_TOKEN"
          }
        }
      }
    }
  }
}
```

3. **Set environment variables**:
```bash
export TWILIO_ACCOUNT_SID="YOUR_TWILIO_ACCOUNT_SID"
export TWILIO_AUTH_TOKEN="your_auth_token"
export TWILIO_PHONE_NUMBER="+18445117954"
```

### Twilio Phone Numbers

- **Primary**: +12393504133 (Tom PA Local)
- **Backup**: +18445117954 (OLD CAMPAIGN TOLL FREE 7954)

### Public Tunnel

Create a Cloudflare tunnel to expose OpenClaw Gateway:
```bash
cloudflared tunnel --url http://localhost:18789
```

Update Twilio webhook URLs to point to your tunnel + `/voice` endpoint.

## Troubleshooting

### Common Issues

1. **"GET THE APP" Error**: 
   - This refers to a non-existent iOS app
   - Use Telegram bot @TomQF2025_bot for mobile access

2. **Twilio Webhook Errors**:
   - Check that webhook URL is accessible: `curl https://your-tunnel.trycloudflare.com/voice`
   - Verify OpenClaw Gateway is running on port 18789
   - Confirm voice-call plugin is enabled and configured

3. **Call Connection Issues**:
   - Check Twilio call logs in console
   - Verify phone numbers are correctly configured
   - Ensure tunnel is active and routing properly

### Debug Steps

1. **Check OpenClaw status**:
```bash
openclaw status
```

2. **View gateway logs**:
```bash
openclaw logs
```

3. **Test webhook endpoint**:
```bash
curl -X POST https://your-tunnel.trycloudflare.com/voice -d "test=1"
```

4. **Check call logs**:
```bash
cat /Users/tomfuselier/.openclaw/voice-calls/calls.jsonl
```

## Architecture

```
Phone Call → Twilio → Cloudflare Tunnel → OpenClaw Gateway → Voice Plugin → AI Assistant
```

1. **Inbound**: Tom calls Twilio number → webhook triggers OpenClaw → AI responds with voice
2. **Outbound**: AI initiates call via Twilio API → connects to Tom's phone

## Files

- `calls.jsonl`: Call logs and transcripts
- `openclaw.json`: Main configuration file
- Twilio phone number webhooks point to tunnel URL

## Status

- ✅ Twilio integration configured
- ✅ Phone numbers routed to OpenClaw
- ✅ Cloudflare tunnel active
- ⚠️ Voice-call plugin needs final configuration verification
- 🔄 Testing in progress

---

**Last Updated**: 2026-05-11
**Status**: Deployed and testing