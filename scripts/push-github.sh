#!/bin/bash
# Auto-sync to GitHub — runs as a persistent workflow.
# Polls every 30s for new commits on main; pushes when it detects one.

REPO="https://${GITHUB_TOKEN}@github.com/marcelopedemonte-ctrl/Asistencias-Integrales-ERP-platform.git"
LAST_HASH=""

echo "🔄 GitHub Auto-Sync iniciado"
echo "   Repo: github.com/marcelopedemonte-ctrl/Asistencias-Integrales-ERP-platform"
echo "   Intervalo: 30s"
echo ""

while true; do
  CURRENT_HASH=$(git rev-parse HEAD 2>/dev/null)

  if [ -z "$CURRENT_HASH" ]; then
    sleep 30
    continue
  fi

  if [ "$CURRENT_HASH" != "$LAST_HASH" ]; then
    if [ -n "$LAST_HASH" ]; then
      MSG=$(git log --oneline -1 2>/dev/null | cut -c 9-)
      echo "[$(date '+%H:%M:%S')] Nuevo commit detectado — pushing..."
      echo "  ↳ ${CURRENT_HASH:0:7} $MSG"
    fi

    OUTPUT=$(git push "$REPO" +main:main 2>&1 | grep -v "ghp_")
    EXIT=$?

    if [ $EXIT -eq 0 ]; then
      echo "[$(date '+%H:%M:%S')] ✅ Push exitoso → GitHub"
    else
      echo "[$(date '+%H:%M:%S')] ⚠️  Push falló:"
      echo "$OUTPUT" | grep -v "ghp_"
    fi

    LAST_HASH="$CURRENT_HASH"
  fi

  sleep 30
done
