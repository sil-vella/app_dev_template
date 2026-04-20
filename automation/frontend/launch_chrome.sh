#!/bin/bash

# Flutter wf_template (flutter_base_06) on Chrome with filtered Logger output.
# Env files match expenvs.sh: local Flask -> .env.local, VPS -> .env.prod

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
FLUTTER_DIR="$REPO_ROOT/app_codebase/flutter_base_06"

BACKEND_TARGET="${1:-local}"
if [[ "$BACKEND_TARGET" == "vps" ]]; then
  FRONTEND_ENV="$REPO_ROOT/.env.prod"
  ENV_LABEL=".env.prod (VPS)"
else
  FRONTEND_ENV="$REPO_ROOT/.env.local"
  ENV_LABEL=".env.local (local)"
fi

if [[ ! -f "$FRONTEND_ENV" ]]; then
  if [[ "$BACKEND_TARGET" == "vps" ]]; then
    echo "❌ $FRONTEND_ENV not found — create it for VPS builds (same convention as: expenvs run prod)."
    exit 1
  fi
  echo "⚠️  Warning: $FRONTEND_ENV not found — dart-defines from env will be empty."
  echo "   Create repo-root .env.local (same convention as: expenvs run local)."
else
  set -a
  # shellcheck source=/dev/null
  source "$FRONTEND_ENV"
  set +a
  echo "✅ Loaded $ENV_LABEL from: $FRONTEND_ENV"
  if [[ -n "${GOOGLE_CLIENT_ID:-}" ]]; then
    echo "   GOOGLE_CLIENT_ID (web): ${GOOGLE_CLIENT_ID:0:40}... (length=${#GOOGLE_CLIENT_ID})"
  else
    echo "   ❌ GOOGLE_CLIENT_ID is empty — Google Sign-In on web may fail. Set it in $FRONTEND_ENV"
  fi
fi

# API / WS: prefer values from the chosen env file; local-only defaults if unset.
if [[ -z "${API_URL:-}" ]]; then
  if [[ "$BACKEND_TARGET" != "vps" ]]; then
    API_URL="http://localhost:5001"
    echo "ℹ️  API_URL unset in env — using default for local: $API_URL"
  else
    echo "❌ API_URL unset in $FRONTEND_ENV — set it for VPS."
    exit 1
  fi
fi

if [[ -z "${WS_URL:-}" ]]; then
  if [[ "$BACKEND_TARGET" != "vps" ]]; then
    WS_URL="ws://localhost:8080"
    echo "ℹ️  WS_URL unset in env — using default for local: $WS_URL"
  else
    echo "❌ WS_URL unset in $FRONTEND_ENV — set it for VPS."
    exit 1
  fi
fi

echo "🌐 Backend ($BACKEND_TARGET): API_URL=$API_URL  WS_URL=$WS_URL"

LOG_DIR="$REPO_ROOT/.logs"
SERVER_LOG_FILE="$LOG_DIR/flutter_chrome_app_logger.log"
mkdir -p "$LOG_DIR"
echo "📝 Writing filtered AppLogger lines to: $SERVER_LOG_FILE"

if [[ ! -d "$FLUTTER_DIR" ]]; then
  echo "❌ Flutter project not found: $FLUTTER_DIR"
  exit 1
fi
cd "$FLUTTER_DIR"

echo "🚀 Launching wf_template on Chrome (filtered Logger output)..."
echo "ℹ️  Firebase Analytics DebugView (web): Google Analytics Debugger extension in THIS Chrome profile."
echo "   https://chrome.google.com/webstore/detail/google-analytics-debugger/jnkmfdileelhofjcijamephohjechhna"

filter_logs() {
  while IFS= read -r line; do
    if echo "$line" | grep -q "\[.*\] \[.*\] \[AppLogger\]"; then
      timestamp=$(echo "$line" | sed -n 's/^\[\([^]]*\)\].*/\1/p')
      level=$(echo "$line" | sed -n 's/^\[[^]]*\] \[\([^]]*\)\].*/\1/p')
      message=$(echo "$line" | sed -n 's/^\[[^]]*\] \[[^]]*\] \[AppLogger\] //p')
      [[ -z "$timestamp" || -z "$level" || -z "$message" ]] && continue

      case "$level" in
        ERROR) color="\033[31m" ;;
        WARNING) color="\033[33m" ;;
        INFO) color="\033[32m" ;;
        DEBUG) color="\033[36m" ;;
        *) color="\033[37m" ;;
      esac

      echo "[$timestamp] [$level] $message" >> "$SERVER_LOG_FILE"
      echo -e "${color}[$timestamp] [$level] $message\033[0m"
    fi
  done
}

# shellcheck source=/dev/null
source "$SCRIPT_DIR/dart_defines_from_env.sh"
DART_DEFINE_ARGS=()
while IFS= read -r line; do
  [[ -n "$line" ]] && DART_DEFINE_ARGS+=("$line")
done < <(build_dart_defines_from_env "$FRONTEND_ENV")

DART_DEFINE_ARGS+=(--dart-define=API_URL="$API_URL" --dart-define=WS_URL="$WS_URL")
DART_DEFINE_ARGS+=(--dart-define=FIREBASE_SWITCH="${FIREBASE_SWITCH:-true}")
DART_DEFINE_ARGS+=( \
  --dart-define=JWT_ACCESS_TOKEN_EXPIRES=3600 \
  --dart-define=JWT_REFRESH_TOKEN_EXPIRES=604800 \
  --dart-define=JWT_TOKEN_REFRESH_COOLDOWN=300 \
  --dart-define=JWT_TOKEN_REFRESH_INTERVAL=3600 \
  --dart-define=FLUTTER_KEEP_SCREEN_ON=true \
  --dart-define=DEBUG_MODE=true \
  --dart-define=ENABLE_REMOTE_LOGGING=true \
)

GOOGLE_IN_DEFINES=false
for arg in "${DART_DEFINE_ARGS[@]}"; do
  if [[ "$arg" == --dart-define=GOOGLE_CLIENT_ID=* ]]; then
    GOOGLE_IN_DEFINES=true
    VAL="${arg#--dart-define=GOOGLE_CLIENT_ID=}"
    VAL="${VAL%\"}"
    VAL="${VAL#\"}"
    echo "   Dart-define GOOGLE_CLIENT_ID: ${VAL:0:40}... (length=${#VAL})"
    break
  fi
done
if [[ "$GOOGLE_IN_DEFINES" == false ]]; then
  echo "   ❌ GOOGLE_CLIENT_ID not in dart-defines — add GOOGLE_CLIENT_ID=... to $FRONTEND_ENV"
fi
echo "   Total dart-defines: ${#DART_DEFINE_ARGS[@]}"

if [[ "${OSTYPE:-}" == darwin* ]]; then
  echo "🛑 Quitting Google Chrome (all windows)..."
  osascript -e 'quit app "Google Chrome"' 2>/dev/null || true
  for _ in $(seq 1 20); do
    if ! pgrep -qf "/Applications/Google Chrome.app" 2>/dev/null; then
      break
    fi
    sleep 0.5
  done
  if pgrep -qf "/Applications/Google Chrome.app" 2>/dev/null; then
    echo "⚠️  Chrome still running — force closing..."
    pkill -9 -f "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" 2>/dev/null || true
    sleep 1
  fi
  echo "⏳ Waiting 5s before launch..."
  sleep 5
else
  echo "ℹ️  Non-macOS: skip quitting Chrome; close Chrome manually if the profile is locked."
fi

chmod +x "$SCRIPT_DIR/chrome_no_disable_extensions.sh" 2>/dev/null || true
export CHROME_EXECUTABLE="$SCRIPT_DIR/chrome_no_disable_extensions.sh"

CHROME_USER_DATA_DIR="${CHROME_USER_DATA_DIR:-$HOME/.flutter_chrome_profile_wf_template}"
CHROME_PROFILE_DIR="${CHROME_PROFILE_DIR:-Default}"
echo "🌐 Chrome user-data-dir: $CHROME_USER_DATA_DIR (profile: $CHROME_PROFILE_DIR)"

echo "🎯 flutter run -d chrome (project: $FLUTTER_DIR)"
flutter run \
  -d chrome \
  --web-port=3002 \
  --web-hostname=localhost \
  --web-browser-flag="--user-data-dir=$CHROME_USER_DATA_DIR" \
  --web-browser-flag="--profile-directory=$CHROME_PROFILE_DIR" \
  "${DART_DEFINE_ARGS[@]}" 2>&1 | filter_logs

echo "✅ Flutter run finished"
echo "📝 Logger file: $SERVER_LOG_FILE"
