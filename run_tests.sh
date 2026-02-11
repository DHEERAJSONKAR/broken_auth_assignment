#!/bin/bash

# Broken Authentication Assignment - Automated Test Script
# Make sure server is running before executing this script

EMAIL="sonkardheeraj544@gmail.com"
PASSWORD="password123"
OUTPUT_FILE="output.txt"

echo "=== BROKEN AUTHENTICATION ASSIGNMENT - TEST OUTPUT ===" > $OUTPUT_FILE
echo "Email Used: $EMAIL" >> $OUTPUT_FILE
echo "Date: $(date)" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

# Step 1: Login
echo "===========================================" >> $OUTPUT_FILE
echo "STEP 1: LOGIN" >> $OUTPUT_FILE
echo "===========================================" >> $OUTPUT_FILE
echo "Command:" >> $OUTPUT_FILE
echo "curl -X POST http://localhost:3000/auth/login \\" >> $OUTPUT_FILE
echo "  -H \"Content-Type: application/json\" \\" >> $OUTPUT_FILE
echo "  -d '{\"email\":\"$EMAIL\",\"password\":\"$PASSWORD\"}'" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

LOGIN_RESPONSE=$(curl -s -X POST http://localhost:3000/auth/login \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"$EMAIL\",\"password\":\"$PASSWORD\"}")

echo "Response:" >> $OUTPUT_FILE
echo "$LOGIN_RESPONSE" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

# Extract loginSessionId
SESSION_ID=$(echo $LOGIN_RESPONSE | grep -o '"loginSessionId":"[^"]*"' | cut -d'"' -f4)

if [ -z "$SESSION_ID" ]; then
    echo "Error: Failed to get loginSessionId" | tee -a $OUTPUT_FILE
    exit 1
fi

echo "Step 1 Complete: Session ID = $SESSION_ID"
echo "CHECK SERVER TERMINAL FOR OTP!"
echo ""
echo "Server Terminal Output:" >> $OUTPUT_FILE
echo "[CHECK SERVER TERMINAL] - [OTP] Session $SESSION_ID generated: XXXXXX" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

# Prompt for OTP
read -p "Enter OTP from server terminal: " OTP

if [ -z "$OTP" ]; then
    echo "Error: OTP is required" | tee -a $OUTPUT_FILE
    exit 1
fi

# Step 2: Verify OTP
echo "===========================================" >> $OUTPUT_FILE
echo "STEP 2: VERIFY OTP" >> $OUTPUT_FILE
echo "===========================================" >> $OUTPUT_FILE
echo "Command:" >> $OUTPUT_FILE
echo "curl -c cookies.txt -X POST http://localhost:3000/auth/verify-otp \\" >> $OUTPUT_FILE
echo "  -H \"Content-Type: application/json\" \\" >> $OUTPUT_FILE
echo "  -d '{\"loginSessionId\":\"$SESSION_ID\",\"otp\":\"$OTP\"}'" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

VERIFY_RESPONSE=$(curl -s -c cookies.txt -X POST http://localhost:3000/auth/verify-otp \
  -H "Content-Type: application/json" \
  -d "{\"loginSessionId\":\"$SESSION_ID\",\"otp\":\"$OTP\"}")

echo "Response:" >> $OUTPUT_FILE
echo "$VERIFY_RESPONSE" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

if [[ $VERIFY_RESPONSE == *"Invalid OTP"* ]] || [[ $VERIFY_RESPONSE == *"expired"* ]] || [[ $VERIFY_RESPONSE == *"error"* ]]; then
    echo "Error: OTP verification failed" | tee -a $OUTPUT_FILE
    echo "$VERIFY_RESPONSE" | tee -a $OUTPUT_FILE
    exit 1
fi

echo "Step 2 Complete: OTP Verified"
echo ""

# Step 3: Get Token
echo "===========================================" >> $OUTPUT_FILE
echo "STEP 3: GET TOKEN" >> $OUTPUT_FILE
echo "===========================================" >> $OUTPUT_FILE
echo "Command:" >> $OUTPUT_FILE
echo "curl -b cookies.txt -X POST http://localhost:3000/auth/token" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

TOKEN_RESPONSE=$(curl -s -b cookies.txt -X POST http://localhost:3000/auth/token)

echo "Response:" >> $OUTPUT_FILE
echo "$TOKEN_RESPONSE" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

# Extract access token
ACCESS_TOKEN=$(echo $TOKEN_RESPONSE | grep -o '"access_token":"[^"]*"' | cut -d'"' -f4)

if [ -z "$ACCESS_TOKEN" ]; then
    echo "Error: Failed to get access token" | tee -a $OUTPUT_FILE
    exit 1
fi

echo "Step 3 Complete: JWT Token Obtained"
echo ""

# Step 4: Access Protected Route
echo "===========================================" >> $OUTPUT_FILE
echo "STEP 4: ACCESS PROTECTED ROUTE" >> $OUTPUT_FILE
echo "===========================================" >> $OUTPUT_FILE
echo "Command:" >> $OUTPUT_FILE
echo "curl -H \"Authorization: Bearer $ACCESS_TOKEN\" \\" >> $OUTPUT_FILE
echo "  http://localhost:3000/protected" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

PROTECTED_RESPONSE=$(curl -s -H "Authorization: Bearer $ACCESS_TOKEN" \
  http://localhost:3000/protected)

echo "Response:" >> $OUTPUT_FILE
echo "$PROTECTED_RESPONSE" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE

# Extract success flag
SUCCESS_FLAG=$(echo $PROTECTED_RESPONSE | grep -o '"success_flag":"[^"]*"' | cut -d'"' -f4)

if [ -z "$SUCCESS_FLAG" ]; then
    echo "Error: Failed to get success flag" | tee -a $OUTPUT_FILE
    exit 1
fi

echo "===========================================" >> $OUTPUT_FILE
echo "SUCCESS FLAG OBTAINED:" >> $OUTPUT_FILE
echo "$SUCCESS_FLAG" >> $OUTPUT_FILE
echo "===========================================" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE
echo "BUGS FIXED:" >> $OUTPUT_FILE
echo "1. Logger Middleware - Added missing next() call" >> $OUTPUT_FILE
echo "2. Login Endpoint - Added OTP to console log output" >> $OUTPUT_FILE
echo "3. Server.js - Added cookieParser() middleware" >> $OUTPUT_FILE
echo "4. Token Endpoint - Changed to read session from cookies instead of Authorization header" >> $OUTPUT_FILE
echo "5. Auth Middleware - Added missing next() call after JWT verification" >> $OUTPUT_FILE
echo "" >> $OUTPUT_FILE
echo "All 4 tasks completed successfully!" >> $OUTPUT_FILE

echo ""
echo "Step 4 Complete: Protected Route Accessed"
echo ""
echo "ALL TESTS PASSED!"
echo "Output saved to: $OUTPUT_FILE"
echo "Success Flag: $SUCCESS_FLAG"
echo ""
echo "Next steps:"
echo "1. Review output.txt file"
echo "2. Push code to GitHub"
echo "3. Submit repository link"
