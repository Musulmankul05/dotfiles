#!/bin/bash

IMG=$1
CONF="$HOME/.config/hypr/hyprpaper.conf"

if [ -z "$IMG" ]; then
    echo "Укажи путь к картинке!"
    exit 1
fi

IMG_FULL=$(readlink -f "$IMG")

# 1. Сначала обновляем конфиг, чтобы после перезагрузки обои сохранились
sed -i "s|^preload = .*|preload = $IMG_FULL|" "$CONF"
sed -i "s|^wallpaper = .*|wallpaper = ,$IMG_FULL|" "$CONF"

# 2. Магия hyprctl без ошибок:
# Сначала загружаем новую картинку в память
hyprctl hyprpaper preload "$IMG_FULL"

# Устанавливаем её на ВСЕ мониторы (запятая БЕЗ пробела перед путем)
# Именно отсутствие пробела после запятой лечит "invalid request"
hyprctl hyprpaper wallpaper ",$IMG_FULL"

# Выгружаем все старые обои из памяти, чтобы не жрали RAM
# (Оставляет только текущую активную картинку)
hyprctl hyprpaper unload all

# 3. Остальные твои задачи (цвета, панель)
cp "$IMG_FULL" ~/wallpapers/current_lock.jpg
~/.cargo/bin/matugen image "$IMG_FULL" -t scheme-vibrant
killall waybar && waybar > /dev/null 2>&1 &
swaync-client -rs
