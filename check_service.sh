#!/bin/bash

# Verificar si se pasó un parámetro (nombre del servicio)
if [ $# -eq 0 ]; then
    echo "Uso: $0 <nombre_del_servicio> (ej: $0 nginx)"
    exit 1
fi

SERVICE=$1
LOG_FILE="service_status.log"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# Verificar si el servicio está activo
STATUS=$(sudo systemctl is-active $SERVICE 2>/dev/null)

if [ "$STATUS" = "active" ]; then
    echo "$TIMESTAMP - Servicio $SERVICE: ACTIVO"
    echo "$TIMESTAMP - Servicio $SERVICE: ACTIVO" >> $LOG_FILE
else
    echo "ALERTA: $TIMESTAMP - Servicio $SERVICE: INACTIVO"
    echo "ALERTA: $TIMESTAMP - Servicio $SERVICE: INACTIVO" >> $LOG_FILE
    # Bonus: Notificación por correo (ajusta el destinatario)
    echo "ALERTA: Servicio $SERVICE inactivo en $(hostname)" | mail -s "Alerta de Servicio" admin@tu-dominio.com
fi
