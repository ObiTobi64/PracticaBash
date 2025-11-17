#!/bin/bash

LOG_DIR="/var/log"
BACKUP_DIR="/backup/logs"
OLD_LOGS=$(find $LOG_DIR -type f -mtime +7 -name "*.log" 2>/dev/null)
ACTION_LOG="cleanup_actions.log"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# Crear directorio de backup si no existe
mkdir -p $BACKUP_DIR

# Log inicial
echo "$TIMESTAMP - Iniciando limpieza de logs antiguos" >> $ACTION_LOG

if [ -z "$OLD_LOGS" ]; then
    echo "$TIMESTAMP - No se encontraron logs antiguos" >> $ACTION_LOG
    exit 0
fi

for LOG in $OLD_LOGS; do
    FILENAME=$(basename $LOG)
    ARCHIVE="$BACKUP_DIR/${FILENAME%.log}_$(date +%Y%m%d).tar.gz"
    
    # Comprimir
    tar -czf $ARCHIVE $LOG
    if [ $? -eq 0 ]; then
        echo "$TIMESTAMP - Comprimido: $LOG -> $ARCHIVE" >> $ACTION_LOG
        # Eliminar original
        rm $LOG
        echo "$TIMESTAMP - Eliminado: $LOG" >> $ACTION_LOG
    else
        echo "$TIMESTAMP - ERROR al comprimir: $LOG" >> $ACTION_LOG
    fi
done

echo "$TIMESTAMP - Limpieza completada" >> $ACTION_LOG
