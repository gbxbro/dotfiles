#!/bin/sh
# Non-blocking real internet connectivity indicator for tmux status bar.
# Tests actual HTTP reachability (detects dead WAN / captive portals even when Wi-Fi is connected).

PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

UID_NUM=$(id -u)
CACHE_FILE="/tmp/tmux-net-status-${UID_NUM}"
LOCK_DIR="/tmp/tmux-net-status-${UID_NUM}.lock"
TTL=4
LOCK_TIMEOUT=15

ONLINE_OUT='#[fg=#9ece6a,bg=#24283b]  NET '
OFFLINE_OUT='#[fg=#15161e,bg=#f7768e,bold]  OFFLINE '
CHECKING_OUT='#[fg=#a9b1d6,bg=#24283b]  ... '

now=$(date +%s)

file_age() {
  [ -e "$1" ] || return 1
  mtime=$(stat -f %m "$1" 2>/dev/null) || return 1
  echo $((now - mtime))
}

check_online() {
  # 1. Apple captive portal endpoint (macOS native, detects captive portals & dead WAN)
  if curl -fsS --connect-timeout 1.5 --max-time 2 \
    -H "Cache-Control: no-cache" \
    "http://captive.apple.com/hotspot-detect.html" 2>/dev/null \
    | grep -qi "<title>Success</title>"; then
    return 0
  fi

  # 2. Cloudflare HTTP 204 endpoint (fallback)
  code=$(curl -sS --connect-timeout 1.5 --max-time 2 \
    -o /dev/null -w "%{http_code}" \
    "http://cp.cloudflare.com/generate_204" 2>/dev/null)
  [ "$code" = "204" ] && return 0

  # 3. Google HTTP 204 endpoint (second fallback)
  code=$(curl -sS --connect-timeout 1.5 --max-time 2 \
    -o /dev/null -w "%{http_code}" \
    "http://connectivitycheck.gstatic.com/generate_204" 2>/dev/null)
  [ "$code" = "204" ] && return 0

  return 1
}

update_cache() {
  prev=""
  [ -f "$CACHE_FILE" ] && prev=$(cat "$CACHE_FILE" 2>/dev/null)

  if check_online; then
    state="online"
  else
    state="offline"
  fi

  tmp="${CACHE_FILE}.tmp.$$"
  printf '%s\n' "$state" > "$tmp" && mv -f "$tmp" "$CACHE_FILE"

  if [ "$prev" != "$state" ]; then
    tmux refresh-client -S 2>/dev/null || true
  fi
}

render_state() {
  case "$1" in
    online)  printf '%s' "$ONLINE_OUT" ;;
    offline) printf '%s' "$OFFLINE_OUT" ;;
    *)       printf '%s' "$CHECKING_OUT" ;;
  esac
}

if [ "$1" = "--refresh" ]; then
  trap '' HUP
  trap 'rmdir "$LOCK_DIR" 2>/dev/null || true' EXIT INT TERM
  update_cache
  exit 0
fi

# Clean up stale lock if an earlier background probe was killed unexpectedly
if [ -d "$LOCK_DIR" ]; then
  lock_age=$(file_age "$LOCK_DIR" || echo 0)
  if [ "$lock_age" -gt "$LOCK_TIMEOUT" ] || [ "$lock_age" -lt 0 ]; then
    rmdir "$LOCK_DIR" 2>/dev/null || true
  fi
fi

if [ -f "$CACHE_FILE" ]; then
  age=$(file_age "$CACHE_FILE" || echo 999)
  current=$(cat "$CACHE_FILE" 2>/dev/null)
  render_state "$current"

  if [ "$age" -ge "$TTL" ] || [ "$age" -lt 0 ]; then
    if mkdir "$LOCK_DIR" 2>/dev/null; then
      nohup /bin/sh "$0" --refresh </dev/null >/dev/null 2>&1 &
    fi
  fi
else
  if mkdir "$LOCK_DIR" 2>/dev/null; then
    trap 'rmdir "$LOCK_DIR" 2>/dev/null || true' EXIT INT TERM
    update_cache
  fi
  current=$(cat "$CACHE_FILE" 2>/dev/null)
  render_state "$current"
fi
