#!/bin/bash
# health-check.sh - Пълна проверка на здравето на системата
# Категория 5: Автоматизация

echo "=========================================="
echo "    ПЪЛНА ПРОВЕРКА НА СИСТЕМАТА"
echo "=========================================="
echo "  Дата: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=========================================="
echo ""

WARNINGS=0
ERRORS=0

# Функция за статус
check_status() {
    local name="$1"
    local status="$2"
    local message="$3"
    
    if [ "$status" == "OK" ]; then
        echo "  [OK]      $name: $message"
    elif [ "$status" == "WARNING" ]; then
        echo "  [WARNING] $name: $message"
        ((WARNINGS++))
    else
        echo "  [ERROR]   $name: $message"
        ((ERRORS++))
    fi
}

# 1. CPU натоварване
echo "--- 1. CPU ---"
LOAD=$(cat /proc/loadavg 2>/dev/null | awk '{print $1}')
CORES=$(nproc 2>/dev/null || echo 1)
if [ "$(echo "$LOAD < $CORES" | bc 2>/dev/null)" == "1" ]; then
    check_status "CPU Load" "OK" "Load: $LOAD (ядра: $CORES)"
else
    check_status "CPU Load" "WARNING" "Високо натоварване: $LOAD (ядра: $CORES)"
fi
echo ""

# 2. RAM
echo "--- 2. Памет ---"
if command -v free &>/dev/null; then
    MEM_TOTAL=$(free | awk '/^Mem:/ {print $2}')
    MEM_USED=$(free | awk '/^Mem:/ {print $3}')
    MEM_PERCENT=$((MEM_USED * 100 / MEM_TOTAL))
    
    if [ "$MEM_PERCENT" -lt 80 ]; then
        check_status "RAM" "OK" "${MEM_PERCENT}% използвана"
    elif [ "$MEM_PERCENT" -lt 95 ]; then
        check_status "RAM" "WARNING" "${MEM_PERCENT}% използвана"
    else
        check_status "RAM" "ERROR" "${MEM_PERCENT}% използвана - критично!"
    fi
fi
echo ""

# 3. Дисково пространство
echo "--- 3. Дисково пространство ---"
df -h | tail -n +2 | while read -r line; do
    usage=$(echo "$line" | awk '{print $5}' | tr -d '%')
    mount=$(echo "$line" | awk '{print $6}')
    total=$(echo "$line" | awk '{print $2}')
    
    if [ "$usage" -lt 80 ] 2>/dev/null; then
        check_status "Disk $mount" "OK" "${usage}% от $total"
    elif [ "$usage" -lt 95 ] 2>/dev/null; then
        check_status "Disk $mount" "WARNING" "${usage}% от $total"
    else
        check_status "Disk $mount" "ERROR" "${usage}% от $total - критично!"
    fi
done
echo ""

# 4. Мрежа
echo "--- 4. Мрежа ---"
if ping -c 1 -W 2 8.8.8.8 &>/dev/null; then
    check_status "Internet" "OK" "Връзката работи"
else
    check_status "Internet" "ERROR" "Няма интернет връзка!"
fi

if ping -c 1 -W 2 google.com &>/dev/null; then
    check_status "DNS" "OK" "DNS работи"
else
    check_status "DNS" "WARNING" "DNS може да не работи"
fi
echo ""

# 5. Uptime
echo "--- 5. Uptime ---"
UPTIME=$(uptime -p 2>/dev/null || uptime)
check_status "Uptime" "OK" "$UPTIME"
echo ""

# 6. Процеси
echo "--- 6. Процеси ---"
ZOMBIE=$(ps aux | awk '$8 ~ /Z/ {count++} END {print count+0}')
if [ "$ZOMBIE" -eq 0 ]; then
    check_status "Zombie процеси" "OK" "Няма zombie процеси"
else
    check_status "Zombie процеси" "WARNING" "$ZOMBIE zombie процеси"
fi
echo ""

# Обобщение
echo "=========================================="
echo "         ОБОБЩЕНИЕ"
echo "=========================================="
echo "  Грешки:         $ERRORS"
echo "  Предупреждения: $WARNINGS"
if [ "$ERRORS" -eq 0 ] && [ "$WARNINGS" -eq 0 ]; then
    echo "  Състояние:      СИСТЕМАТА Е ЗДРАВА"
elif [ "$ERRORS" -eq 0 ]; then
    echo "  Състояние:      ВНИМАНИЕ - има предупреждения"
else
    echo "  Състояние:      КРИТИЧНО - има грешки!"
fi
echo "=========================================="
