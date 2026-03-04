#!/bin/bash
# backup.sh - Архивира папка с дата в името
# Категория 2: Управление на файлове
# Употреба: ./backup.sh <source_dir> [destination_dir]

SOURCE_DIR="$1"
DEST_DIR="${2:-./backups}"
DATE=$(date '+%Y-%m-%d_%H-%M-%S')

# Проверка за аргументи
if [ -z "$SOURCE_DIR" ]; then
    echo "Употреба: $0 <source_dir> [destination_dir]"
    echo "Пример: $0 /home/user/documents /tmp/backups"
    exit 1
fi

# Проверка дали source директорията съществува
if [ ! -d "$SOURCE_DIR" ]; then
    echo "ГРЕШКА: Директорията '$SOURCE_DIR' не съществува!"
    exit 1
fi

# Създаване на destination директория
mkdir -p "$DEST_DIR"

# Име на архива
DIR_NAME=$(basename "$SOURCE_DIR")
BACKUP_NAME="${DIR_NAME}_backup_${DATE}.tar.gz"
BACKUP_PATH="${DEST_DIR}/${BACKUP_NAME}"

echo "=========================================="
echo "       АРХИВИРАНЕ НА ПАПКА"
echo "=========================================="
echo ""
echo "Източник: $SOURCE_DIR"
echo "Дестинация: $BACKUP_PATH"
echo "Дата: $DATE"
echo ""

# Създаване на архива
echo "Създаване на архив..."
tar -czf "$BACKUP_PATH" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")" 2>/dev/null

if [ $? -eq 0 ]; then
    BACKUP_SIZE=$(du -h "$BACKUP_PATH" | awk '{print $1}')
    echo "Архивът е създаден успешно!"
    echo "Размер: $BACKUP_SIZE"
    echo "Файл: $BACKUP_PATH"
else
    echo "ГРЕШКА: Архивирането е неуспешно!"
    exit 1
fi

echo ""
echo "=========================================="
