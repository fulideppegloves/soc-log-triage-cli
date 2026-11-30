#!/bin/bash
ACCESS_LOG="$1"
AUTH_LOG="$2"
ALLOWLIST="${3:-allowlist.txt}"

if [ -z "$ACCESS_LOG" ] || [ ! -f "$ACCESS_LOG" ]; then
  echo "Usage: ./soc_triage.sh <access_log> [auth_log] [allowlist_file]"
  exit 1
fi

echo "=========================================="
echo "   SOC L1 AUTOMATED TRIAGE REPORT (v0.3)"
echo "   Web Log:  $ACCESS_LOG"
[ -n "$AUTH_LOG" ] && echo "   Auth Log: $AUTH_LOG"
[ -f "$ALLOWLIST" ] && echo "   Allowlist: $ALLOWLIST"
echo "=========================================="

echo -e "\n[1] TOP SUSPICIOUS USER-AGENTS (Non-Browser):"
grep -v "Mozilla/5.0 (" "$ACCESS_LOG" | awk -F'"' '{print $6}' | sort | uniq -c | sort -nr | head -n 10

echo -e "\n[2] CRITICAL: SUCCESSFUL SENSITIVE FILE / SQLi HITS (HTTP 200):"
grep -E "UNION|SELECT|%27|/\.env" "$ACCESS_LOG" | grep " 200 " | awk '{print $1, $7, $9}' | sort | uniq -c | sort -nr

echo -e "\n[3] TOP ATTACKING SOURCE IPs (Web):"
if [ -f "$ALLOWLIST" ]; then
  grep -v "Mozilla/5.0 (" "$ACCESS_LOG" | awk '{print $1}' | grep -vxFf "$ALLOWLIST" | sort | uniq -c | sort -nr | head -n 10
else
  grep -v "Mozilla/5.0 (" "$ACCESS_LOG" | awk '{print $1}' | sort | uniq -c | sort -nr | head -n 10
fi

if [ -n "$AUTH_LOG" ] && [ -f "$AUTH_LOG" ]; then
  echo -e "\n[4] HIGH-PRIORITY: DUAL-SOURCE IPs (SSH + Web Correlation):"
  SSH_TMP=$(mktemp)
  WEB_TMP=$(mktemp)

  if [ -f "$ALLOWLIST" ]; then
    grep "Failed password" "$AUTH_LOG" | awk '{print $(NF-3)}' | sort -u | grep -vxFf "$ALLOWLIST" > "$SSH_TMP"
    grep -iE "(\.env|wp-login|%27|\" (403|404|500) )" "$ACCESS_LOG" | awk '{print $1}' | sort -u | grep -vxFf "$ALLOWLIST" > "$WEB_TMP"
  else
    grep "Failed password" "$AUTH_LOG" | awk '{print $(NF-3)}' | sort -u > "$SSH_TMP"
    grep -iE "(\.env|wp-login|%27|\" (403|404|500) )" "$ACCESS_LOG" | awk '{print $1}' | sort -u > "$WEB_TMP"
  fi

  DUAL_HITS=$(grep -Fxf "$SSH_TMP" "$WEB_TMP")
  if [ -n "$DUAL_HITS" ]; then
    echo "$DUAL_HITS"
  else
    echo "None detected."
  fi

  rm -f "$SSH_TMP" "$WEB_TMP"
fi
