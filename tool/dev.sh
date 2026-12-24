#!/usr/bin/env bash
# Pile de développement locale de SpotShare, sans toucher la vraie base :
# émulateurs Firebase (Auth 9099, Firestore 8080) + données de démo + API sur 127.0.0.1:8000.
#
#   tool/dev.sh            démarre tout (émulateurs, seed, API) en arrière-plan
#   tool/dev.sh stop       arrête l'API et les émulateurs
#   tool/dev.sh seed       remet les données de démo dans les émulateurs
#   tool/dev.sh test       lance les tests pytest de l'API (puis remet les données de démo)
#   tool/dev.sh status     indique ce qui tourne
#   tool/dev.sh env        affiche les variables pour lancer l'API ou un script à la main
#
# Journaux : tool/.dev/emulators.log et tool/.dev/api.log
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
STATE="$ROOT/tool/.dev"
mkdir -p "$STATE/uploads"

export JAVA_HOME="${JAVA_HOME:-$HOME/dev/jdk-17}"
export PATH="$JAVA_HOME/bin:$PATH"
FIREBASE="${FIREBASE:-$HOME/dev/firebase-tools/node_modules/.bin/firebase}"
PROJECT="spotshare-dc95e"

# Variables lues par l'API (server/config.py, server/firebase.py) et par le seed
export FIRESTORE_EMULATOR_HOST="127.0.0.1:8080"
export FIREBASE_AUTH_EMULATOR_HOST="127.0.0.1:9099"
export GCLOUD_PROJECT="$PROJECT"
export PYTHONIOENCODING="utf-8"
export PUBLIC_URL="http://127.0.0.1:8000"
export UPLOAD_DIR="$STATE/uploads"
export no_proxy="localhost,127.0.0.1${no_proxy:+,$no_proxy}"

case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) WINDOWS=1; VENV_PY="$ROOT/server/.venv/Scripts/python.exe" ;;
  *) WINDOWS=0; VENV_PY="$ROOT/server/.venv/bin/python" ;;
esac

port_open() { curl -s -o /dev/null --noproxy '*' --max-time 1 "http://127.0.0.1:$1" ; }

wait_port() {  # wait_port <port> <nom> <secondes>
  for _ in $(seq 1 "$3"); do port_open "$1" && return 0; sleep 1; done
  echo "Échec : $2 ne répond pas sur le port $1 (voir $STATE/*.log)" >&2; exit 1
}

kill_port() {  # arrête le processus qui écoute sur ce port
  if [ "$WINDOWS" = 1 ]; then
    powershell.exe -NoProfile -Command "Get-NetTCPConnection -LocalPort $1 -State Listen -ErrorAction SilentlyContinue | ForEach-Object { Stop-Process -Id \$_.OwningProcess -Force -ErrorAction SilentlyContinue }" >/dev/null 2>&1 || true
  else
    fuser -k "$1/tcp" >/dev/null 2>&1 || true
  fi
}

launch() {  # launch <journal> <dossier> <programme> <arguments…> : lance en arrière-plan, détaché du terminal
  local log="$1" dir="$2"; shift 2
  if [ "$WINDOWS" = 1 ]; then
    # Sous Windows, un processus lancé avec nohup meurt avec Git Bash : on passe par Start-Process
    local exe args="" arg
    exe="$(cygpath -w "$1")"; shift
    for arg in "$@"; do args="$args'$arg',"; done
    powershell.exe -NoProfile -Command "Start-Process -WindowStyle Hidden -FilePath '$exe' \
      -ArgumentList ${args%,} -WorkingDirectory '$(cygpath -w "$dir")' \
      -RedirectStandardOutput '$(cygpath -w "$log")' -RedirectStandardError '$(cygpath -w "$log").err'"
  else
    (cd "$dir" && nohup "$@" > "$log" 2>&1 &)
  fi
}

ensure_venv() {
  if [ ! -x "$VENV_PY" ]; then
    echo "Création de server/.venv…"
    python -m venv "$ROOT/server/.venv" 2>/dev/null || python3 -m venv "$ROOT/server/.venv"
    "$VENV_PY" -m pip install -q -r "$ROOT/server/requirements-dev.txt"
  fi
}

start_emulators() {
  if port_open 8080 && port_open 9099; then echo "Émulateurs déjà lancés."; return; fi
  echo "Démarrage des émulateurs Firebase…"
  local firebase="$FIREBASE"
  [ "$WINDOWS" = 1 ] && firebase="$FIREBASE.cmd"
  launch "$STATE/emulators.log" "$ROOT" "$firebase" emulators:start --only auth,firestore --project "$PROJECT"
  wait_port 9099 "l'émulateur Auth" 90
  wait_port 8080 "l'émulateur Firestore" 90
}

seed() {
  echo "Données de démo…"
  "$VENV_PY" "$ROOT/server/scripts/seed.py"
}

start_api() {
  if port_open 8000; then echo "Le port 8000 est déjà pris (API déjà lancée ?)."; return; fi
  echo "Démarrage de l'API sur $PUBLIC_URL…"
  launch "$STATE/api.log" "$ROOT/server" "$VENV_PY" -m uvicorn main:app --host 127.0.0.1 --port 8000
  wait_port 8000 "l'API" 30
}

stop_all() {
  echo "Arrêt de l'API et des émulateurs…"
  kill_port 8000
  kill_port 9099
  kill_port 8080
  kill_port 4400  # hub des émulateurs
  kill_port 4500  # journaux des émulateurs
}

status() {
  for p in "9099 émulateur Auth" "8080 émulateur Firestore" "8000 API"; do
    set -- $p
    if port_open "$1"; then echo "✔ ${*:2} (port $1)"; else echo "✘ ${*:2} (port $1)"; fi
  done
}

case "${1:-start}" in
  start)
    ensure_venv; start_emulators; seed; start_api
    echo
    echo "Prêt. API : $PUBLIC_URL/docs"
    echo "Comptes : <uid>@spotshare.test (me, lea, yanis, sarah, tom, nina, spam), mot de passe dans server/scripts/seed_data.py"
    echo "App : flutter run -d web-server --web-port 5000 --dart-define=USE_EMULATORS=true --dart-define=API_URL=$PUBLIC_URL"
    ;;
  stop) stop_all ;;
  seed) ensure_venv; seed ;;
  test)
    ensure_venv; start_emulators
    (cd "$ROOT/server" && "$VENV_PY" -m pytest -q "${@:2}") || status_code=$?
    seed
    exit "${status_code:-0}"
    ;;
  status) status ;;
  env)
    echo "export FIRESTORE_EMULATOR_HOST=$FIRESTORE_EMULATOR_HOST FIREBASE_AUTH_EMULATOR_HOST=$FIREBASE_AUTH_EMULATOR_HOST GCLOUD_PROJECT=$GCLOUD_PROJECT PUBLIC_URL=$PUBLIC_URL UPLOAD_DIR=$UPLOAD_DIR"
    ;;
  *) sed -n '2,13p' "$0"; exit 1 ;;
esac
