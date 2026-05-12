#!/bin/bash

# OpenClaw Voice Calling - Cloudflare Tunnel Setup Script
# Creates a public tunnel for Twilio webhooks

echo "🦞 Setting up OpenClaw Voice Calling tunnel..."

# Kill any existing tunnels
echo "Stopping existing tunnels..."
pkill -f cloudflared 2>/dev/null || true
sleep 2

# Start new tunnel for OpenClaw Gateway
echo "Starting Cloudflare tunnel for port 18789..."
cloudflared tunnel --url http://localhost:18789 > /tmp/openclaw-voice-tunnel.log 2>&1 &

# Wait for tunnel to establish
echo "Waiting for tunnel to connect..."
sleep 5

# Extract the tunnel URL
TUNNEL_URL=$(grep -o "https://.*\.trycloudflare\.com" /tmp/openclaw-voice-tunnel.log | head -1)

if [ -z "$TUNNEL_URL" ]; then
    echo "❌ Failed to create tunnel. Check logs:"
    cat /tmp/openclaw-voice-tunnel.log
    exit 1
fi

echo "✅ Tunnel created: $TUNNEL_URL"
echo "🔗 Webhook URL: $TUNNEL_URL/voice"

# Update Twilio webhook URLs if credentials are available
if [ ! -z "$TWILIO_ACCOUNT_SID" ] && [ ! -z "$TWILIO_AUTH_TOKEN" ]; then
    echo "📞 Updating Twilio webhook URLs..."
    
    # Update main phone numbers
    curl -X POST "https://api.twilio.com/2010-04-01/Accounts/$TWILIO_ACCOUNT_SID/IncomingPhoneNumbers/PNf3e7f24c681dc1ca2e99dfcdeecf0ec1.json" \
        -u "$TWILIO_ACCOUNT_SID:$TWILIO_AUTH_TOKEN" \
        -d "VoiceUrl=$TUNNEL_URL/voice" \
        -d "VoiceMethod=POST" > /dev/null 2>&1
    
    curl -X POST "https://api.twilio.com/2010-04-01/Accounts/$TWILIO_ACCOUNT_SID/IncomingPhoneNumbers/PN07678d25a8e26763f303352f6f510221.json" \
        -u "$TWILIO_ACCOUNT_SID:$TWILIO_AUTH_TOKEN" \
        -d "VoiceUrl=$TUNNEL_URL/voice" \
        -d "VoiceMethod=POST" > /dev/null 2>&1
    
    echo "✅ Twilio webhooks updated"
else
    echo "⚠️  Twilio credentials not found. Update webhooks manually:"
    echo "   +12393504133 → $TUNNEL_URL/voice"
    echo "   +18445117954 → $TUNNEL_URL/voice"
fi

echo ""
echo "🎯 Next steps:"
echo "   1. Update OpenClaw config publicUrl to: $TUNNEL_URL"
echo "   2. Restart OpenClaw gateway: openclaw gateway restart"
echo "   3. Test by calling: +12393504133 or +18445117954"
echo ""
echo "📝 Tunnel log: tail -f /tmp/openclaw-voice-tunnel.log"

# Keep the script running to show status
echo "🔄 Tunnel is running. Press Ctrl+C to stop."
trap 'echo "🛑 Stopping tunnel..."; pkill -f cloudflared; exit 0' INT
tail -f /tmp/openclaw-voice-tunnel.log