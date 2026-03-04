#!/bin/bash
# permissions-check.sh - Проверява права на файлове в директория
# Категория 3: Потребители и права
# Употреба: ./permissions-check.sh <directory>

TARGET_DIR="${1:-.}"

# Проверка дали директорията съществува
if [ ! -d "$TARGET_DIR" ]; then
    echo "ГРЕШКА: Директорията '$TARGET_DIR' не съществува!"
    exit 1
fi

echo "=========================================="
echo "    ПРОВЕРКА НА ПРАВА НА ФАЙЛОВЕ"
echo "=========================================="
echo ""
echo "Директория: $(realpath "$TARGET_DIR")"
echo ""

# Права на файлове
echo "--- Файлове и техните права ---"
printf "%-12s %-10s %-10s %-8s %s\n" "ПРАВА" "СОБСТВ." "ГРУПА" "РАЗМЕР" "ИМЕ"
printf "%-12s %-10s %-10s %-8s %s\n" "-----" "------" "-----" "------" "---"
find "$TARGET_DIR" -maxdepth 1 -type f -exec ls -lh {} \; 2>/dev/null | \
    awk '{printf "%-12s %-10s %-10s %-8s %s\n", $1, $3, $4, $5, $NF}'
echo ""

# Файлове с особени права
echo "--- Файлове със SUID/SGID бит ---"
SUID_FILES=$(find "$TARGET_DIR" -perm /6000 -type f 2>/dev/null)
if [ -n "$SUID_FILES" ]; then
    echo "$SUID_FILES" | while read -r f; do
        ls -la "$f"
    done
else
    echo "  Няма файлове със SUID/SGID бит"
fi
echo ""

# Файлове достъпни за всички (world-writable)
echo "--- World-writable файлове ---"
WW_FILES=$(find "$TARGET_DIR" -perm -o+w -type f 2>/dev/null)
if [ -n "$WW_FILES" ]; then
    echo "$WW_FILES" | while read -r f; do
        ls -la "$f"
    done
    echo "  ВНИМАНИЕ: Тези файлове могат да бъдат променяни от всеки!"
else
    echo "  Няма world-writable файлове"
fi
echo ""

# Файлове без собственик
echo "--- Файлове без собственик ---"
NOOWNER=$(find "$TARGET_DIR" -nouser -o -nogroup 2>/dev/null)
if [ -n "$NOOWNER" ]; then
    echo "$NOOWNER"
else
    echo "  Всички файлове имат валиден собственик"
fi
echo ""

echo "=========================================="
echo "  Генерирано на: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=========================================="
