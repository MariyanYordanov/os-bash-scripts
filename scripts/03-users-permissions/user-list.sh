#!/bin/bash
# user-list.sh - Списък на потребители в системата
# Категория 3: Потребители и права

echo "=========================================="
echo "     СПИСЪК НА ПОТРЕБИТЕЛИ"
echo "=========================================="
echo ""

# Текущ потребител
echo "--- Текущ потребител ---"
echo "Потребител: $(whoami)"
echo "UID: $(id -u)"
echo "GID: $(id -g)"
echo "Групи: $(groups)"
echo ""

# Системни потребители (UID < 1000)
echo "--- Системни потребители (UID < 1000) ---"
printf "%-20s %-8s %-8s %s\n" "ПОТРЕБИТЕЛ" "UID" "GID" "SHELL"
printf "%-20s %-8s %-8s %s\n" "----------" "---" "---" "-----"
while IFS=: read -r user _ uid gid _ _ shell; do
    if [ "$uid" -lt 1000 ] 2>/dev/null; then
        printf "%-20s %-8s %-8s %s\n" "$user" "$uid" "$gid" "$shell"
    fi
done < /etc/passwd
echo ""

# Обикновени потребители (UID >= 1000)
echo "--- Обикновени потребители (UID >= 1000) ---"
printf "%-20s %-8s %-8s %-30s %s\n" "ПОТРЕБИТЕЛ" "UID" "GID" "HOME" "SHELL"
printf "%-20s %-8s %-8s %-30s %s\n" "----------" "---" "---" "----" "-----"
while IFS=: read -r user _ uid gid _ home shell; do
    if [ "$uid" -ge 1000 ] 2>/dev/null; then
        printf "%-20s %-8s %-8s %-30s %s\n" "$user" "$uid" "$gid" "$home" "$shell"
    fi
done < /etc/passwd
echo ""

# Логнати потребители
echo "--- Логнати потребители ---"
who 2>/dev/null || echo "Няма логнати потребители (или командата 'who' не е налична)"
echo ""

# Брой потребители
TOTAL=$(wc -l < /etc/passwd)
SYSTEM=$(awk -F: '$3 < 1000 {count++} END {print count}' /etc/passwd)
REGULAR=$(awk -F: '$3 >= 1000 {count++} END {print count}' /etc/passwd)

echo "--- Обобщение ---"
echo "Общо потребители: $TOTAL"
echo "Системни: $SYSTEM"
echo "Обикновени: $REGULAR"
echo ""
echo "=========================================="
