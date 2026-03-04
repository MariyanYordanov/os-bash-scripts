#!/bin/bash
# log-analyzer.sh - Търси грешки в лог файлове
# Категория 4: Мониторинг
# Употреба: ./log-analyzer.sh [log_directory] [pattern]

LOG_DIR="${1:-/var/log}"
PATTERN="${2:-error|fail|critical|warning}"

echo "=========================================="
echo "     АНАЛИЗ НА ЛОГ ФАЙЛОВЕ"
echo "=========================================="
echo ""
echo "Директория: $LOG_DIR"
echo "Търсен шаблон: $PATTERN"
echo ""

# Проверка дали директорията съществува
if [ ! -d "$LOG_DIR" ]; then
    echo "ГРЕШКА: Директорията '$LOG_DIR' не съществува!"
    exit 1
fi

# Списък на лог файлове
echo "--- Налични лог файлове ---"
LOG_FILES=$(find "$LOG_DIR" -name "*.log" -type f 2>/dev/null)
if [ -z "$LOG_FILES" ]; then
    LOG_FILES=$(find "$LOG_DIR" -type f -readable 2>/dev/null | head -20)
fi

echo "$LOG_FILES" | while read -r logfile; do
    if [ -f "$logfile" ]; then
        size=$(du -h "$logfile" 2>/dev/null | awk '{print $1}')
        lines=$(wc -l < "$logfile" 2>/dev/null)
        echo "  [$size, $lines реда] $logfile"
    fi
done
echo ""

# Анализ на грешки
echo "--- Анализ на грешки ---"
TOTAL_ERRORS=0

echo "$LOG_FILES" | while read -r logfile; do
    if [ -f "$logfile" ] && [ -r "$logfile" ]; then
        ERRORS=$(grep -ic "$PATTERN" "$logfile" 2>/dev/null)
        if [ "$ERRORS" -gt 0 ] 2>/dev/null; then
            echo ""
            echo "  Файл: $logfile ($ERRORS съвпадения)"
            echo "  Последни 5 грешки:"
            grep -i "$PATTERN" "$logfile" 2>/dev/null | tail -5 | while read -r line; do
                echo "    > $line"
            done
        fi
    fi
done
echo ""

# Статистика по тип грешка
echo "--- Статистика по тип ---"
for type in error fail critical warning; do
    COUNT=$(find "$LOG_DIR" -type f -readable -exec grep -il "$type" {} \; 2>/dev/null | wc -l)
    echo "  $type: $COUNT файла"
done
echo ""

# Последни записи
echo "--- Последни 10 записа от syslog (ако е наличен) ---"
if [ -f "$LOG_DIR/syslog" ]; then
    tail -10 "$LOG_DIR/syslog"
elif [ -f "$LOG_DIR/messages" ]; then
    tail -10 "$LOG_DIR/messages"
else
    echo "  syslog/messages не е наличен"
fi
echo ""

echo "=========================================="
echo "  Генерирано на: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=========================================="
