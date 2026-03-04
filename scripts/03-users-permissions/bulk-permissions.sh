#!/bin/bash
# bulk-permissions.sh - Променя права на много файлове наведнъж
# Категория 3: Потребители и права
# Употреба: ./bulk-permissions.sh <directory> <permissions> [file_pattern]

TARGET_DIR="$1"
PERMISSIONS="$2"
PATTERN="${3:-*}"

# Проверка за аргументи
if [ -z "$TARGET_DIR" ] || [ -z "$PERMISSIONS" ]; then
    echo "Употреба: $0 <directory> <permissions> [file_pattern]"
    echo ""
    echo "Примери:"
    echo "  $0 /var/www 755                  # Всички файлове с 755"
    echo "  $0 /var/www 644 '*.html'         # Само .html файлове"
    echo "  $0 ./scripts +x '*.sh'           # Добави execute на .sh файлове"
    exit 1
fi

# Проверка дали директорията съществува
if [ ! -d "$TARGET_DIR" ]; then
    echo "ГРЕШКА: Директорията '$TARGET_DIR' не съществува!"
    exit 1
fi

echo "=========================================="
echo "  МАСОВА ПРОМЯНА НА ПРАВА"
echo "=========================================="
echo ""
echo "Директория: $TARGET_DIR"
echo "Нови права: $PERMISSIONS"
echo "Файлов шаблон: $PATTERN"
echo ""

# Намиране на файлове
FILES=$(find "$TARGET_DIR" -name "$PATTERN" -type f 2>/dev/null)
FILE_COUNT=$(echo "$FILES" | grep -c . 2>/dev/null)

if [ -z "$FILES" ]; then
    echo "Няма намерени файлове, съвпадащи с '$PATTERN'."
    exit 0
fi

echo "Намерени файлове: $FILE_COUNT"
echo ""

# Показване на текущите права
echo "--- Текущи права ---"
echo "$FILES" | head -10 | while read -r file; do
    current=$(stat -c '%a %n' "$file" 2>/dev/null)
    echo "  $current"
done
if [ "$FILE_COUNT" -gt 10 ]; then
    echo "  ... и още $((FILE_COUNT - 10)) файла"
fi
echo ""

# Прилагане на новите права
echo "Прилагане на нови права ($PERMISSIONS)..."
CHANGED=0
ERRORS=0

echo "$FILES" | while read -r file; do
    chmod "$PERMISSIONS" "$file" 2>/dev/null
    if [ $? -eq 0 ]; then
        ((CHANGED++))
    else
        echo "  ГРЕШКА: Не може да се променят правата на: $file"
        ((ERRORS++))
    fi
done

# Показване на новите права
echo ""
echo "--- Нови права ---"
echo "$FILES" | head -10 | while read -r file; do
    current=$(stat -c '%a %n' "$file" 2>/dev/null)
    echo "  $current"
done
echo ""

echo "Промяната е завършена."
echo ""
echo "=========================================="
