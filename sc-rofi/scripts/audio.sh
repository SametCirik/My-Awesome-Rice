#!/bin/bash

# --- Film Modu Durumunu Kontrol Et ---
if pgrep -f "chips_detector.py" > /dev/null || pgrep -x "easyeffects" > /dev/null; then
    FILM_STATUS="AÇIK (Kapatmak için tıkla)"
else
    FILM_STATUS="KAPALI (Açmak için tıkla)"
fi

# --- Alt Menü Seçenekleri ---
MENU="1. Ses Çıkış Cihazını Değiştir\n2. Film Modu: $FILM_STATUS"
SECIM=$(echo -e "$MENU" | rofi -dmenu -i -p "Ses Ayarları")

case "$SECIM" in
    *"1. Ses Çıkış Cihazını Değiştir"*)
        # SENİN ESKİ AUDIO.SH KODLARIN BURADA ÇALIŞACAK
        SINKS=$(pactl list sinks | grep -E 'Sink #|Description:' | sed 's/Sink #//' | sed 's/Description: //' | xargs -n2 -d'\n' | awk -F' ' '{print $1 " | " substr($0, index($0,$2))}')

        if [ -z "$SINKS" ]; then
            notify-send "SC-ROFI" "⚠️ Hiçbir ses cihazı bulunamadı!"
            exit 1
        fi

        SELECTED=$(echo "$SINKS" | rofi -dmenu -i -p "🔊 Çıkış Cihazı Seç")

        if [ -n "$SELECTED" ]; then
            SINK_ID=$(echo "$SELECTED" | awk '{print $1}')
            DEVICE_NAME=$(echo "$SELECTED" | cut -d'|' -f2-)
            pactl set-default-sink "$SINK_ID"
            pactl list sink-inputs short | cut -f1 | while read stream; do
                pactl move-sink-input "$stream" "$SINK_ID"
            done
            notify-send "SC-ROFI" "🎧 Ses Değişti: $DEVICE_NAME" -i audio-volume-high
        fi
        ;;
        
    *"2. Film Modu"*)
        # Film modunu açıp kapatan scripti tetikle
        ~/.config/awesome/sc-rofi/scripts/audio_toggle.sh
        ;;
        
    *)
        exit 0
        ;;
esac
