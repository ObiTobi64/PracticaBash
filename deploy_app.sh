#!/bin/bash

# ==============================
# CONFIGURACIÓN
# ==============================
REPO_URL="https://github.com/rayner-villalba-coderoad-com/clash-of-clan"
APP_DIR="/var/www/clash-of-clan"
LOG_FILE="/var/log/deploy.log"
SERVICE_NAME="nginx"   # Cambia por tu servicio si usas pm2 o node

# Webhook (Slack o Discord) — opcional
WEBHOOK_URL="https://discordapp.com/api/webhooks/1438581811247579328/Vic1fb__CVCDtn4B1LbCB7-v6WvqrXr-JftJkzV8jpyXllD-TTzCaRT0emMpzrGJUCUf"   # Ejemplo: https://discord.com/api/webhooks/XXXXX/XXXXX

# ==============================
# FUNCIONES DE UTILIDAD
# ==============================
log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') — $1" | tee -a "$LOG_FILE"
}

notify() {
    if [[ -n "$WEBHOOK_URL" ]]; then
        curl -H "Content-Type: application/json" \
             -X POST \
             -d "{\"content\": \"$1\"}" \
             "$WEBHOOK_URL" >/dev/null 2>&1
    fi
}

# ==============================
# INICIO DEL DEPLOY
# ==============================
log "===== INICIO DEL DEPLOY ====="
notify "🚀 Iniciando despliegue automático en el servidor..."

# ==============================
# 1. CLONAR O ACTUALIZAR REPO
# ==============================
if [[ ! -d "$APP_DIR" ]]; then
    log "Directorio no existe. Clonando repositorio..."
    git clone "$REPO_URL" "$APP_DIR" 2>>"$LOG_FILE"
    if [[ $? -ne 0 ]]; then
        log "❌ ERROR: Fallo al clonar el repositorio."
        notify "❌ ERROR en el deploy: No se pudo clonar el repositorio."
        exit 1
    fi
else
    log "Repositorio detectado. Actualizando con git pull..."
    cd "$APP_DIR"
    git pull origin main 2>>"$LOG_FILE"
    if [[ $? -ne 0 ]]; then
        log "❌ ERROR: git pull falló. Abortando despliegue."
        notify "❌ ERROR en el deploy: git pull falló."
        exit 1
    fi
fi

# ==============================
# 2. REINICIAR SERVICIO
# ==============================
log "Reiniciando servicio: $SERVICE_NAME..."

systemctl restart "$SERVICE_NAME" 2>>"$LOG_FILE"

if [[ $? -ne 0 ]]; then
    log "❌ ERROR: No se pudo reiniciar el servicio $SERVICE_NAME."
    notify "❌ ERROR en el deploy: Falla al reiniciar el servicio $SERVICE_NAME."
    exit 1
fi

log "Servicio $SERVICE_NAME reiniciado correctamente."

# ==============================
# FIN DEL DEPLOY
# ==============================
log "===== DEPLOY COMPLETADO EXITOSAMENTE ====="
notify "✅ Deploy completado correctamente en el servidor."

exit 0

