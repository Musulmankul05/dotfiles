#!/bin/bash

# Массив конфигов, которые нужно линковать
CONFIGS=("hypr" "waybar" "swaync" "wofi" "rofi")

# Проверяем, передал ли пользователь название темы
if [ -z "$1" ]; then
    echo "Бро, напиши название темы: ./switch.sh mac или ./switch.sh minimal"
    exit 1
fi

THEME_DIR="$HOME/.config/themes/$1"

# Проверяем, существует ли такая папка
if [ ! -d "$THEME_DIR" ]; then
    echo "Ошибка: Темы '$1' не существует в ~/.config/themes/"
    exit 1
fi

echo "Меняем тему на: $1..."

# Проходимся по списку софта и пересоздаем ссылки
for cfg in "${CONFIGS[@]}"; do
    # Удаляем старую ссылку/папку
    rm -rf "$HOME/.config/$cfg"

    # Создаем новую ссылку, если в теме есть такой конфиг
    if [ -d "$THEME_DIR/$cfg" ]; then
        ln -s "$THEME_DIR/$cfg" "$HOME/.config/$cfg"
        echo " - Ссылка для $cfg создана"
    fi
done

# Перезапускаем сервисы, чтобы изменения применились сразу
echo "Перезагружаем интерфейс..."
hyprctl reload
killall waybar; waybar &
swaync-client -R && swaync-client -rs
# Если юзаешь обои через скрипт — дерни и его
~/.config/hypr/wall.sh ~/.config/hypr/wallpapers/current_wall.png

notify-send "Theme Switched" "Тема $1 успешно применена!"
