#!/bin/bash

IMG=$1

if [ -z "$IMG" ]; then
    echo "Укажи путь к картинке!"
    exit 1
fi

# 0. Копируем обои для Hyprlock (чтобы он их размывал)
cp "$IMG" ~/.config/hypr/wallpapers/current_lock.jpg

# 1. Меняем обои в hyprpaper
hyprctl hyprpaper preload "$IMG"
hyprctl hyprpaper wallpaper ",$IMG"

# 2. Генерим новые цвета во все шаблоны
echo "" | ~/.cargo/bin/matugen image "$IMG" -t scheme-vibrant

# 3. Жестко перезапускаем Waybar
killall waybar
sleep 0.5
waybar > /dev/null 2>&1 &
# Обновляем цвета уведомлений без закрытия демона
swaync-client -rs
