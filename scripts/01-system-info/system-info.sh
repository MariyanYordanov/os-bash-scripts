#!/bin/bash
# system-info.sh - Показва информация за системата: CPU, RAM, Disk, OS версия
# Категория 1: Информация за системата

echo "=========================================="
echo "       СИСТЕМНА ИНФОРМАЦИЯ"
echo "=========================================="
echo ""

# Операционна система
echo "--- Операционна система ---"
if [ -f /etc/os-release ]; then
    source /etc/os-release
    echo "Дистрибуция: $NAME $VERSION"
else
    echo "OS: $(uname -s) $(uname -r)"
fi
echo "Kernel: $(uname -r)"
echo "Архитектура: $(uname -m)"
echo "Hostname: $(hostname)"
echo ""

# CPU информация
echo "--- CPU Информация ---"
if [ -f /proc/cpuinfo ]; then
    echo "Модел: $(grep 'model name' /proc/cpuinfo | head -1 | cut -d: -f2 | xargs)"
    echo "Ядра: $(nproc)"
    echo "Процесори: $(grep -c 'processor' /proc/cpuinfo)"
else
    echo "CPU: $(sysctl -n machdep.cpu.brand_string 2>/dev/null || echo 'N/A')"
fi
echo ""

# RAM информация
echo "--- RAM Информация ---"
if command -v free &>/dev/null; then
    free -h | awk '/^Mem:/ {printf "Общо: %s\nИзползвана: %s\nСвободна: %s\n", $2, $3, $4}'
else
    echo "Команда 'free' не е налична"
fi
echo ""

# Disk информация
echo "--- Дисково пространство ---"
df -h / | awk 'NR==2 {printf "Общо: %s\nИзползвано: %s (%s)\nСвободно: %s\n", $2, $3, $5, $4}'
echo ""

# Uptime
echo "--- Uptime ---"
uptime
echo ""

echo "=========================================="
echo "  Генерирано на: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=========================================="
