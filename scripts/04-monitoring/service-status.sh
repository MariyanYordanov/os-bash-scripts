#!/bin/bash
# service-status.sh - Проверява състояние на услуги
# Категория 4: Мониторинг

echo "=========================================="
echo "    СЪСТОЯНИЕ НА УСЛУГИ"
echo "=========================================="
echo ""

# Списък на важни услуги за проверка
SERVICES=("ssh" "sshd" "cron" "nginx" "apache2" "httpd" "mysql" "mariadb" "postgresql" "docker" "firewalld" "ufw" "rsyslog" "systemd-journald" "NetworkManager")

# Проверка дали systemctl е наличен
if command -v systemctl &>/dev/null; then
    echo "--- Състояние на услуги (systemd) ---"
    printf "%-25s %-12s %-12s %s\n" "УСЛУГА" "СТАТУС" "ENABLED" "ОПИСАНИЕ"
    printf "%-25s %-12s %-12s %s\n" "------" "------" "-------" "--------"
    
    for service in "${SERVICES[@]}"; do
        STATUS=$(systemctl is-active "$service" 2>/dev/null)
        ENABLED=$(systemctl is-enabled "$service" 2>/dev/null)
        
        if [ "$STATUS" != "inactive" ] && [ "$STATUS" != "" ]; then
            DESC=$(systemctl show "$service" --property=Description --value 2>/dev/null)
            printf "%-25s %-12s %-12s %s\n" "$service" "$STATUS" "$ENABLED" "$DESC"
        fi
    done
    echo ""
    
    # Неуспешни услуги
    echo "--- Неуспешни услуги ---"
    FAILED=$(systemctl --failed --no-legend 2>/dev/null)
    if [ -n "$FAILED" ]; then
        echo "$FAILED"
    else
        echo "  Няма неуспешни услуги"
    fi
    echo ""
    
    # Всички активни услуги
    echo "--- Всички активни услуги ---"
    systemctl list-units --type=service --state=running --no-legend 2>/dev/null | \
        awk '{print "  "$1}' | head -20
    ACTIVE_COUNT=$(systemctl list-units --type=service --state=running --no-legend 2>/dev/null | wc -l)
    echo "  Общо активни: $ACTIVE_COUNT"
    
else
    echo "systemctl не е наличен. Проверка чрез service..."
    for service in "${SERVICES[@]}"; do
        STATUS=$(service "$service" status 2>/dev/null && echo "running" || echo "stopped")
        echo "  $service: $STATUS"
    done
fi

echo ""
echo "=========================================="
echo "  Генерирано на: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=========================================="
