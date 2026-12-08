#!/bin/sh
BASE="${1:-http://app:5000}"; EXPECTED="${2:-}"; PASS=0; FAIL=0
check() {
  if [ "$2" -eq 0 ]; then PASS=$((PASS+1)); echo "[PASSED] $1"
  else FAIL=$((FAIL+1)); echo "[FAILED] $1"; fi
}
code() { curl -s -o /dev/null -w '%{http_code}' --max-time 10 "$@"; }
HEALTH=$(curl -s --max-time 10 "$BASE/api/health")
echo "$HEALTH" | grep -q '"ok":true'; check "health returns ok:true" $?
if [ -n "$EXPECTED" ]; then
  echo "$HEALTH" | grep -qF "\"version\":\"$EXPECTED\""; check "version is $EXPECTED" $?
fi
[ "$(code "$BASE/")" = "200" ]; check "home page returns 200" $?
echo "$(curl -s --max-time 10 "$BASE/")" | grep -qF 'id="root"'; check "home page contains id=root" $?
echo "$(curl -s --max-time 10 "$BASE/api/public/ecoles")" | grep -q '"code"'; check "public ecoles contains code" $?
[ "$(code -X POST -H 'Content-Type: application/json' -d '{"email":"x@x.com","password":"wrong"}' "$BASE/api/auth/login")" = "401" ]; check "login with wrong password returns 401" $?
echo "$(curl -s --max-time 10 -X POST -H 'Content-Type: application/json' -d '{"email":"superadmin@edupilot-demo.tn","password":"Demo#Saas2026"}' "$BASE/api/auth/login")" | grep -q '"token"'; check "demo superadmin login returns token" $?
[ "$(code "$BASE/api/auth/me")" = "401" ]; check "auth/me without token returns 401" $?
curl -s -D - -o /dev/null --max-time 10 "$BASE/api/health" | grep -qi "x-content-type-options: nosniff"; check "security header is present" $?
echo "Total: $PASS passed, $FAIL failed"
if [ "$FAIL" -eq 0 ]; then echo "SMOKE RESULT: PASSED"; exit 0
else echo "SMOKE RESULT: FAILED"; exit 1; fi