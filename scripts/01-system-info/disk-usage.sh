#!/bin/bash
# disk-usage.sh - Показва използване на дисковото пространство
# Категория 1: Информация за системата

echo "=========================================="
echo "    ДИСКОВО ПРОСТРАНСТВО"
echo "=========================================="
echo ""

# Общ преглед на всички дискове
echo "--- Всички файлови системи ---"
df -h --output=source,fstype,size,used,avail,pcent,target 2>/dev/null || df -h
echo ""

# Топ 10 директории по размер
echo "--- Топ 10 директории в / (по размер) ---"
du -sh /* 2>/dev/null | sort -rh | head -10
echo ""

# Inode usage
echo "--- Inode използване ---"
df -i / | awk 'NR==2 {printf "Inodes общо: %s\nИзползвани: %s (%s)\nСвободни: %s\n", $2, $3, $5, $4}'
echo ""

# Предупреждение за запълнени дискове
echo "--- Предупреждения ---"
THRESHOLD=80
while read -r line; do
    usage=$(echo "$line" | awk '{print $5}' | tr -d '%')
    mount=$(echo "$line" | awk '{print $6}')
    if [ "$usage" -gt "$THRESHOLD" ] 2>/dev/null; then
        echo "ВНИМАНИЕ: $mount е ${usage}% запълнен!"
    fi
done < <(df -h | tail -n +2)
echo ""

echo "=========================================="
echo "  Генерирано на: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=========================================="
