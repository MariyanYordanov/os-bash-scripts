#!/bin/bash
# organize.sh - Сортира файлове по разширение в папки
# Категория 2: Управление на файлове
# Употреба: ./organize.sh <directory>

TARGET_DIR="$1"

# Проверка за аргументи
if [ -z "$TARGET_DIR" ]; then
    echo "Употреба: $0 <directory>"
    echo "Пример: $0 /home/user/Downloads"
    exit 1
fi

# Проверка дали директорията съществува
if [ ! -d "$TARGET_DIR" ]; then
    echo "ГРЕШКА: Директорията '$TARGET_DIR' не съществува!"
    exit 1
fi

echo "=========================================="
echo "   ОРГАНИЗИРАНЕ НА ФАЙЛОВЕ"
echo "=========================================="
echo ""
echo "Директория: $TARGET_DIR"
echo ""

MOVED=0
SKIPPED=0

# Дефиниране на категории
declare -A CATEGORIES
CATEGORIES[images]="jpg jpeg png gif bmp svg webp ico tiff"
CATEGORIES[documents]="pdf doc docx txt rtf odt xls xlsx pptx csv"
CATEGORIES[archives]="zip tar gz bz2 rar 7z xz"
CATEGORIES[audio]="mp3 wav flac aac ogg wma"
CATEGORIES[video]="mp4 mkv avi mov wmv flv webm"
CATEGORIES[code]="sh py js html css php java c cpp h rb go rs"
CATEGORIES[data]="json xml yaml yml sql db sqlite"

# Обработка на файлове
for file in "$TARGET_DIR"/*; do
    [ -f "$file" ] || continue
    
    filename=$(basename "$file")
    extension="${filename##*.}"
    extension=$(echo "$extension" | tr '[:upper:]' '[:lower:]')
    
    # Пропускане на файлове без разширение
    if [ "$filename" == "$extension" ]; then
        echo "  Пропуснат (без разширение): $filename"
        ((SKIPPED++))
        continue
    fi
    
    # Определяне на категорията
    DEST_FOLDER="other"
    for category in "${!CATEGORIES[@]}"; do
        if echo "${CATEGORIES[$category]}" | grep -qw "$extension"; then
            DEST_FOLDER="$category"
            break
        fi
    done
    
    # Създаване на папка и преместване
    mkdir -p "${TARGET_DIR}/${DEST_FOLDER}"
    mv "$file" "${TARGET_DIR}/${DEST_FOLDER}/" 2>/dev/null
    
    if [ $? -eq 0 ]; then
        echo "  Преместен: $filename -> $DEST_FOLDER/"
        ((MOVED++))
    else
        echo "  ГРЕШКА: Не може да се премести $filename"
        ((SKIPPED++))
    fi
done

echo ""
echo "--- Резултат ---"
echo "Преместени: $MOVED файла"
echo "Пропуснати: $SKIPPED файла"
echo ""
echo "=========================================="
