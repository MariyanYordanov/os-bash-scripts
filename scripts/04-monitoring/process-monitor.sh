#!/bin/bash
# process-monitor.sh - Топ 10 процеси по CPU/RAM използване
# Категория 4: Мониторинг

echo "=========================================="
echo "     МОНИТОРИНГ НА ПРОЦЕСИ"
echo "=========================================="
echo ""

# Общ брой процеси
TOTAL_PROCS=$(ps aux | wc -l)
echo "Общо процеси: $((TOTAL_PROCS - 1))"
echo ""

# Топ 10 по CPU
echo "--- Топ 10 процеси по CPU използване ---"
printf "%-8s %-15s %-8s %-8s %s\n" "PID" "ПОТРЕБИТЕЛ" "CPU%" "MEM%" "КОМАНДА"
printf "%-8s %-15s %-8s %-8s %s\n" "---" "----------" "----" "----" "-------"
ps aux --sort=-%cpu | head -11 | tail -10 | \
    awk '{printf "%-8s %-15s %-8s %-8s %s\n", $2, $1, $3, $4, $11}'
echo ""

# Топ 10 по RAM
echo "--- Топ 10 процеси по RAM използване ---"
printf "%-8s %-15s %-8s %-8s %s\n" "PID" "ПОТРЕБИТЕЛ" "MEM%" "RSS(MB)" "КОМАНДА"
printf "%-8s %-15s %-8s %-8s %s\n" "---" "----------" "----" "-------" "-------"
ps aux --sort=-%mem | head -11 | tail -10 | \
    awk '{printf "%-8s %-15s %-8s %-8.1f %s\n", $2, $1, $4, $6/1024, $11}'
echo ""

# Средни натоварвания
echo "--- Load Average ---"
if [ -f /proc/loadavg ]; then
    read -r one five fifteen _ < /proc/loadavg
    echo "  1 мин:  $one"
    echo "  5 мин:  $five"
    echo "  15 мин: $fifteen"
else
    uptime | awk -F'load average:' '{print $2}'
fi
echo ""

# Обобщение на паметта
echo "--- Обобщение на паметта ---"
if command -v free &>/dev/null; then
    free -h
fi
echo ""

echo "=========================================="
echo "  Генерирано на: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=========================================="
