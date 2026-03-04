#!/bin/bash
# network-info.sh - Показва мрежова конфигурация
# Категория 1: Информация за системата

echo "=========================================="
echo "      МРЕЖОВА ИНФОРМАЦИЯ"
echo "=========================================="
echo ""

# Hostname
echo "--- Hostname ---"
echo "Hostname: $(hostname)"
echo "FQDN: $(hostname -f 2>/dev/null || echo 'N/A')"
echo ""

# IP адреси
echo "--- IP Адреси ---"
if command -v ip &>/dev/null; then
    ip -4 addr show | grep inet | awk '{print $NF": "$2}'
else
    ifconfig | grep 'inet ' | awk '{print $2}'
fi
echo ""

# Мрежови интерфейси
echo "--- Мрежови интерфейси ---"
if command -v ip &>/dev/null; then
    ip link show | grep -E "^[0-9]" | awk -F: '{print $2}' | xargs -I{} echo "  - {}"
else
    ifconfig -a | grep -E "^[a-z]" | awk -F: '{print $1}'
fi
echo ""

# DNS настройки
echo "--- DNS Настройки ---"
if [ -f /etc/resolv.conf ]; then
    grep nameserver /etc/resolv.conf | awk '{print "  DNS сървър: "$2}'
else
    echo "  Не може да се прочете /etc/resolv.conf"
fi
echo ""

# Routing таблица
echo "--- Routing таблица ---"
if command -v ip &>/dev/null; then
    ip route show | head -5
else
    netstat -rn | head -10
fi
echo ""

# Активни връзки
echo "--- Активни връзки (първите 10) ---"
if command -v ss &>/dev/null; then
    ss -tuln | head -11
else
    netstat -tuln | head -11
fi
echo ""

echo "=========================================="
echo "  Генерирано на: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=========================================="
