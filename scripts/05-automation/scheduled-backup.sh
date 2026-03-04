#!/bin/bash
# scheduled-backup.sh - Скрипт за автоматично архивиране чрез cron job
# Категория 5: Автоматизация
#
# Инсталиране в crontab:
#   crontab -e
#   # Ежедневно в 02:00
#   0 2 * * * /path/to/scheduled-backup.sh
#
# Или седмично в неделя в 03:00:
#   0 3 * * 0 /path/to/scheduled-backup.sh

# Конфигурация
BACKUP_DIRS=("/home" "/etc" "/var/www")
BACKUP_DEST="/tmp/scheduled-backups"
LOG_FILE="/tmp/scheduled-backup.log"
MAX_BACKUPS=7  # Пази последните 7 архива
DATE=$(date '+%Y-%m-%d_%H-%M-%S')

# Функция за логване
log_msg() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Създаване на директории
mkdir -p "$BACKUP_DEST"

log_msg "=========================================="
log_msg "  СТАРТИРАНЕ НА АВТОМАТИЧНО АРХИВИРАНЕ"
log_msg "=========================================="

# Архивиране на всяка директория
for dir in "${BACKUP_DIRS[@]}"; do
    if [ -d "$dir" ]; then
        DIR_NAME=$(echo "$dir" | tr '/' '_')
        BACKUP_FILE="${BACKUP_DEST}/${DIR_NAME}_${DATE}.tar.gz"
        
        log_msg "Архивиране на: $dir"
        tar -czf "$BACKUP_FILE" "$dir" 2>/dev/null
        
        if [ $? -eq 0 ]; then
            SIZE=$(du -h "$BACKUP_FILE" | awk '{print $1}')
            log_msg "  Успех: $BACKUP_FILE ($SIZE)"
        else
            log_msg "  ГРЕШКА: Неуспешно архивиране на $dir"
        fi
    else
        log_msg "  ПРЕДУПРЕЖДЕНИЕ: $dir не съществува, пропуснат"
    fi
done

# Почистване на стари архиви
log_msg ""
log_msg "Почистване на стари архиви (по-стари от $MAX_BACKUPS дни)..."
DELETED=$(find "$BACKUP_DEST" -name "*.tar.gz" -mtime +"$MAX_BACKUPS" -delete -print 2>/dev/null | wc -l)
log_msg "  Изтрити стари архиви: $DELETED"

# Обобщение
TOTAL_SIZE=$(du -sh "$BACKUP_DEST" 2>/dev/null | awk '{print $1}')
TOTAL_FILES=$(find "$BACKUP_DEST" -name "*.tar.gz" | wc -l)
log_msg ""
log_msg "--- Обобщение ---"
log_msg "Общ размер на архивите: $TOTAL_SIZE"
log_msg "Брой архиви: $TOTAL_FILES"
log_msg "=========================================="
log_msg ""
