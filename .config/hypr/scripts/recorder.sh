#!/bin/bash

DEST="$HOME/Videos/Grabaciones"
LOCK_FILE="/tmp/grabando.lock"
mkdir -p "$DEST"

# 1. STOP: Si el archivo lock existe, matamos el proceso
if [ -f "$LOCK_FILE" ]; then
  PID=$(cat "$LOCK_FILE")
  # Enviamos SIGINT (2) para que wl-screenrec cierre el video bien
  if kill -2 "$PID" 2>/dev/null; then
    rm "$LOCK_FILE"
    notify-send "Grabador" "Grabación finalizada y guardada" -i video-display
    sleep 1
    exit 0
  else
    # Si el proceso ya no existía (por error), limpiamos el lock
    rm "$LOCK_FILE"
  fi
fi

# 2. SELECCIÓN (Necesario por tus múltiples monitores)
AREA=$(slurp)
[ -z "$AREA" ] && exit 0

# 3. START
NAME="grabacion_$(date +%Y%m%d_%H%M%S).mp4"
notify-send "Grabador" "Grabación iniciada..." -i video-display

# Usamos 'avc', '5Mb' y forzamos el modo de poder para AMD
/usr/bin/wl-screenrec --codec avc --audio --bitrate 1Mb --low-power=off -g "$AREA" -f "$DEST/$NAME" &
# Guardamos el PID exacto del proceso que acabamos de lanzar
echo $! >"$LOCK_FILE"
