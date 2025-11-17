#!/bin/bash

# ======================
# CONFIGURACIÓN
# ======================

CPU_LIMIT=80      # % máximo permitido
RAM_LIMIT=80
DISK_LIMIT=80

LOG_ALERTS="/var/log/alerts.log"
METRICS_DIR="/var/log/metrics"
WEBHOOK_URL="https://discord.com/api/webhooks/1438782521017106514/jzqleGvDApW4WUOE6_UNJvdISPanDIZ9zVkjCw0_92JBFHkxm73gVnONdBEtJpSlVHbr" 
EMAIL=""         # Opcional → correo destino

mkdir -p "$METRICS_DIR"
TODAY_LOG="$METRICS_DIR/metrics_$(date '+%Y%m%d').log"

# ======================
# COLORES PARA TERMINAL
# ======================
GREEN="\e[32m"
RED="\e[31m"
RESET="\e[0m"

# ======================
# FUNCIONES AUXILIARES
# ======================
log_alert() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') — ALERTA — $1" | tee -a "$LOG_ALERTS"
}

save_metrics() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') — CPU: $CPU% | RAM: $RAM% | DISK: $DISK%" >> "$TODAY_LOG"
}

notify() {
    MSG="$1"

    # Enviar por webhook (Slack/Discord)
    if [[ -n "$WEBHOOK_URL" ]]; then
        curl -H "Content-Type: application/json" \
             -X POST \
             -d "{\"content\": \"$MSG\"}" \
             "$WEBHOOK_URL" >/dev/null 2>&1
    fi

    # Enviar por correo (si tienes mailx o sendmail)
    if [[ -n "$EMAIL" ]]; then
        echo "$MSG" | mail -s "ALERTA: Servidor" "$EMAIL"
    fi
}

# ======================
# OBTENER MÉTRICAS
# ======================

# CPU (usando top)
CPU=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}')
CPU=${CPU%.*}

# RAM
RAM=$(free | grep Mem | awk '{print $3/$2 * 100}')
RAM=${RAM%.*}

# DISCO (partición /)
DISK=$(df / | grep / | awk '{print $5}' | tr -d '%')

# ======================
# GUARDAR MÉTRICAS
# ======================
save_metrics

# ======================
# MOSTRAR EN CONSOLA
# ======================
echo -e "Uso CPU:  $( [[ $CPU -gt $CPU_LIMIT ]] && echo -e ${RED}${CPU}%${RESET} || echo -e ${GREEN}${CPU}%${RESET} )"
echo -e "Uso RAM:  $( [[ $RAM -gt $RAM_LIMIT ]] && echo -e ${RED}${RAM}%${RESET} || echo -e ${GREEN}${RAM}%${RESET} )"
echo -e "Uso DISK: $( [[ $DISK -gt $DISK_LIMIT ]] && echo -e ${RED}${DISK}%${RESET} || echo -e ${GREEN}${DISK}%${RESET} )"

# ======================
# VALIDAR LÍMITES
# ======================
ALERTA=0

if [[ $CPU -gt $CPU_LIMIT ]]; then
    log_alert "CPU demasiado alta: $CPU%"
    ALERTA=1
fi

if [[ $RAM -gt $RAM_LIMIT ]]; then
    log_alert "RAM demasiado alta: $RAM%"
    ALERTA=1
fi

if [[ $DISK -gt $DISK_LIMIT ]]; then
    log_alert "DISCO casi lleno: $DISK%"
    ALERTA=1
fi

# ======================
# NOTIFICACIÓN
# ======================
if [[ $ALERTA -eq 1 ]]; then
    notify ":rotating_light: ALERTA: Recursos críticos.
CPU: $CPU%
RAM: $RAM%
DISCO: $DISK%"
fi

