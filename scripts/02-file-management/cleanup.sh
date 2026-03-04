#!/bin/bash
# cleanup.sh - Изтрива файлове по-стари от X дни
# Категория 2: Управление на файлове
# Употреба: ./cleanup.sh <directory> <days> [--dry-run]

TARGET_DIR="$1"
DAYS="$2"
DRY_RUN="$3"

# Проверка за аргументи
if [ -z "$TARGET_DIR" ] || [ -z "$DAYS" ]; then
    echo "Употреба: $0 <directory> <days> [--dry-run]"
    echo "Пример: $0 /tmp 30"
    echo "Пример: $0 /tmp 30 --dry-run  (само показва, без изтриване)"
    exit 1
fi

# Проверка дали директорията съществува
if [ ! -d "$TARGET_DIR" ]; then
    echo "ГРЕШКА: Директорията '$TARGET_DIR' не съществува!"
    exit 1
fi

# Проверка дали DAYS е число
if ! [[ "$DAYS" =~ ^[0-9]+$ ]]; then
    echo "ГРЕШКА: '$DAYS' не е валидно число!"
    exit 1
fi

echo "=========================================="
echo "    ПОЧИСТВАНЕ НА СТАРИ ФАЙЛОВЕ"
echo "=========================================="
echo ""
echo "Директория: $TARGET_DIR"
echo "По-стари от: $DAYS дни"

if [ "$DRY_RUN" == "--dry-run" ]; then
    echo "Режим: DRY RUN (без изтриване)"
fi
echo ""

# Намиране на файлове
FILES=$(find "$TARGET_DIR" -type f -mtime +"$DAYS" 2>/dev/null)
FILE_COUNT=$(echo "$FILES" | grep -c .)

if [ -z "$FILES" ]; then
    echo "Няма файлове по-стари от $DAYS дни."
    exit 0
fi

echo "Намерени файлове ($FILE_COUNT):"
echo "$FILES" | while read -r file; do
    size=$(du -h "$file" 2>/dev/null | awk '{print $1}')
    mod_date=$(stat -c '%y' "$file" 2>/dev/null | cut -d' ' -f1)
    echo "  [$size] $file (модифициран: $mod_date)"
done

echo ""

if [ "$DRY_RUN" == "--dry-run" ]; then
    echo "DRY RUN: Файловете НЕ са изтрити."
else
    echo "Изтриване..."
    find "$TARGET_DIR" -type f -mtime +"$DAYS" -delete 2>/dev/null
    echo "Изтрити са $FILE_COUNT файла."
fi

echo ""
echo "=========================================="
