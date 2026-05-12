#!/bin/bash

# OpenClaw Voice Calling - Test Script
# Tests voice calling functionality

echo "🦞 Testing OpenClaw Voice Calling..."

# Check if required environment variables are set
if [ -z "$TWILIO_ACCOUNT_SID" ] || [ -z "$TWILIO_AUTH_TOKEN" ]; then
    echo "❌ Missing Twilio credentials. Set TWILIO_ACCOUNT_SID and TWILIO_AUTH_TOKEN"
    exit 1
fi

# Test phone number (Tom's number)
TO_NUMBER="+19547905093"
FROM_NUMBER="+12393504133"

# Get current tunnel URL
TUNNEL_URL=$(ps aux | grep cloudflared | grep -o "https://.*\.trycloudflare\.com" | head -1)
if [ -z "$TUNNEL_URL" ]; then
    echo "⚠️  No active Cloudflare tunnel found. Starting one..."
    ./scripts/setup-tunnel.sh &
    sleep 10
    TUNNEL_URL=$(grep -o "https://.*\.trycloudflare\.com" /tmp/openclaw-voice-tunnel.log | head -1)
fi

echo "🌐 Using tunnel: $TUNNEL_URL"

# Test webhook endpoint
echo "🔍 Testing webhook endpoint..."
WEBHOOK_TEST=$(curl -s -w "%{http_code}" -o /dev/null -X POST "$TUNNEL_URL/voice" -d "test=1")

if [ "$WEBHOOK_TEST" = "404" ]; then
    echo "⚠️  Voice webhook endpoint not found. Check OpenClaw voice-call plugin configuration."
elif [ "$WEBHOOK_TEST" = "200" ]; then
    echo "✅ Voice webhook endpoint responding"
else
    echo "🔍 Webhook response: $WEBHOOK_TEST"
fi

# Test call initiation
echo "📞 Initiating test call to $TO_NUMBER..."

CALL_RESPONSE=$(curl -X POST "https://api.twilio.com/2010-04-01/Accounts/$TWILIO_ACCOUNT_SID/Calls.json" \
    -u "$TWILIO_ACCOUNT_SID:$TWILIO_AUTH_TOKEN" \
    -d "To=$TO_NUMBER" \
    -d "From=$FROM_NUMBER" \
    -d "Url=$TUNNEL_URL/voice" \
    -d "Method=POST" 2>/dev/null)

CALL_SID=$(echo "$CALL_RESPONSE" | jq -r '.sid')
CALL_STATUS=$(echo "$CALL_RESPONSE" | jq -r '.status')

if [ "$CALL_SID" != "null" ] && [ "$CALL_SID" != "" ]; then
    echo "✅ Call initiated successfully"
    echo "📞 Call SID: $CALL_SID"
    echo "📊 Status: $CALL_STATUS"
    echo ""
    echo "🔔 Your phone should be ringing now!"
    echo ""
    echo "⏱️  Waiting 30 seconds to check call status..."
    sleep 30
    
    # Check call status
    FINAL_STATUS=$(curl -s "https://api.twilio.com/2010-04-01/Accounts/$TWILIO_ACCOUNT_SID/Calls/$CALL_SID.json" \
        -u "$TWILIO_ACCOUNT_SID:$TWILIO_AUTH_TOKEN" | jq -r '.status')
    
    echo "📊 Final call status: $FINAL_STATUS"
    
    case $FINAL_STATUS in
        "completed")
            echo "✅ Call completed successfully!"
            ;;
        "busy")
            echo "📞 Phone was busy"
            ;;
        "no-answer")
            echo "📞 No answer"
            ;;
        "failed")
            echo "❌ Call failed - check Twilio logs"
            ;;
        *)
            echo "🔍 Call status: $FINAL_STATUS"
            ;;
    esac
    
else
    echo "❌ Failed to initiate call"
    echo "Response: $CALL_RESPONSE"
fi

echo ""
echo "🔍 Check call logs: cat /Users/tomfuselier/.openclaw/voice-calls/calls.jsonl"
echo "📊 Twilio Console: https://console.twilio.com/us1/develop/phone-numbers/manage/incoming"