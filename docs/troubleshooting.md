# Troubleshooting Guide

## Common Issues

### 1. "GET THE APP" Error

**Problem**: Tom sees "GET THE APP" error when trying to use voice calling.

**Solution**: This error refers to a non-existent iOS OpenClaw app. Voice calling works through:
- Phone calls to Twilio numbers
- Telegram bot @TomQF2025_bot for text interface

### 2. Twilio Webhook Not Found (404)

**Problem**: Calls connect but webhook returns 404 Not Found.

**Diagnosis**:
```bash
curl -X POST https://your-tunnel.trycloudflare.com/voice -d "test=1"
```

**Solutions**:
1. **Check OpenClaw voice-call plugin**:
   ```bash
   openclaw plugins list | grep voice-call
   openclaw status | grep -i voice
   ```

2. **Verify plugin configuration**:
   ```bash
   jq '.plugins.entries["voice-call"]' ~/.openclaw/openclaw.json
   ```

3. **Restart OpenClaw**:
   ```bash
   openclaw gateway restart
   ```

### 3. Tunnel Connection Issues

**Problem**: Cloudflare tunnel not accessible externally.

**Diagnosis**:
```bash
# Check if tunnel is running
ps aux | grep cloudflared

# Test tunnel connectivity
curl -s https://your-tunnel.trycloudflare.com/health
```

**Solutions**:
1. **Restart tunnel**:
   ```bash
   pkill cloudflared
   ./scripts/setup-tunnel.sh
   ```

2. **Check firewall settings**:
   - Ensure port 18789 is accessible locally
   - Verify OpenClaw Gateway is running

### 4. Call Connects But No Voice Response

**Problem**: Phone rings, answers, but no AI voice response.

**Diagnosis**:
```bash
# Check OpenClaw logs
openclaw logs | tail -50

# Check call logs
cat ~/.openclaw/voice-calls/calls.jsonl | tail -5

# Test TTS configuration
echo "Test message" | openclaw tts
```

**Solutions**:
1. **Check ElevenLabs API key**:
   ```bash
   echo $ELEVENLABS_API_KEY
   ```

2. **Verify voice-call plugin TTS config**:
   ```json
   {
     "tts": {
       "provider": "elevenlabs",
       "voice": "Mike",
       "model": "eleven_multilingual_v2"
     }
   }
   ```

### 5. Authentication Issues

**Problem**: Twilio webhook authentication fails.

**Solutions**:
1. **Disable signature verification for testing**:
   ```json
   {
     "skipSignatureVerification": true
   }
   ```

2. **Configure proper webhook security**:
   ```json
   {
     "webhookSecurity": {
       "enabled": true,
       "validateSignature": true
     }
   }
   ```

## Diagnostic Commands

### Check System Status
```bash
# Overall system health
openclaw status

# Gateway connectivity
curl -s http://localhost:18789/health

# Plugin status
openclaw plugins list
```

### Test Voice Calling
```bash
# Run complete test
./scripts/test-voice-call.sh

# Manual call test
curl -X POST "https://api.twilio.com/2010-04-01/Accounts/$TWILIO_ACCOUNT_SID/Calls.json" \
  -u "$TWILIO_ACCOUNT_SID:$TWILIO_AUTH_TOKEN" \
  -d "To=+19547905093" \
  -d "From=+12393504133" \
  -d "Url=https://your-tunnel.trycloudflare.com/voice"
```

### Check Configuration
```bash
# Voice plugin config
jq '.plugins.entries["voice-call"]' ~/.openclaw/openclaw.json

# Environment variables
env | grep TWILIO
env | grep ELEVENLABS
```

### Monitor Logs
```bash
# OpenClaw logs
openclaw logs --follow

# Tunnel logs
tail -f /tmp/openclaw-voice-tunnel.log

# Call logs
tail -f ~/.openclaw/voice-calls/calls.jsonl
```

## Configuration Validation

### Required Environment Variables
- `TWILIO_ACCOUNT_SID`
- `TWILIO_AUTH_TOKEN`
- `TWILIO_PHONE_NUMBER`
- `ELEVENLABS_API_KEY`

### Required OpenClaw Config
```json
{
  "plugins": {
    "entries": {
      "voice-call": {
        "enabled": true,
        "config": {
          "provider": "twilio",
          "fromNumber": "+12393504133",
          "toNumber": "+19547905093",
          "publicUrl": "https://your-tunnel.trycloudflare.com",
          "twilio": {
            "accountSid": "AC...",
            "authToken": "TWILIO_AUTH_TOKEN"
          }
        }
      }
    }
  }
}
```

### Twilio Phone Number Configuration
Both numbers should have webhook URLs set to:
- `https://your-tunnel.trycloudflare.com/voice`
- Method: POST
- Status: Active

## Getting Help

1. **Check OpenClaw docs**: https://docs.openclaw.ai/
2. **Voice plugin docs**: Check plugin documentation
3. **Twilio console**: https://console.twilio.com/
4. **Debug mode**: Run OpenClaw with verbose logging

## Success Indicators

✅ **Working System Shows**:
- `openclaw status` shows no errors
- Tunnel accessible externally
- Voice plugin loaded and configured
- Test calls connect and respond
- Call logs show successful interactions