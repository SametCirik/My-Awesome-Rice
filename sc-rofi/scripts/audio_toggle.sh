#!/bin/bash

# ==============================================================================
# FILM & CHIPS DETECTOR TOGGLE SCRIPT
# ==============================================================================
# Bu betik Rofi menüsünden çağrıldığında:
# 1. chips_detector.py zaten çalışıyorsa durdurur ve EasyEffects'i kapatır.
# 2. Çalışmıyorsa kullanıcıya "Mikrofon kullanılsın mı?" sorusu sorar.
# 3. Seçime göre EasyEffects (Compressor) ve Python scriptini başlatır.
# ==============================================================================

SCRIPT_PATH="$HOME/.config/awesome/sc-rofi/scripts/chips_detector.py"

# --- 1. KONTROL: Zaten çalışıyor mu? ---
if pgrep -f "chips_detector.py" > /dev/null; then
    # Eğer çalışıyorsa kapatma işlemlerini yap
    pkill -f "chips_detector.py"
    
    # Mikrofonu güvenlik amacıyla tekrar Mute (Sessiz) durumuna al
    wpctl set-mute @DEFAULT_AUDIO_SOURCE@ 1
    
    # EasyEffects profilini standart hale getir veya kapat
    easyeffects -k 2>/dev/null
    
    # Ekrana bildirim gönder
    notify-send -i audio-volume-high "SC-Rofi Ses Modu" "Film ve Chips Detector KAPATILDI."
    exit 0
fi

# --- 2. GÜVENLİK SORUSU: Rofi Menüsü ---
# Kullanıcıya mikrofon dinlemesini açmak isteyip istemediğini soruyoruz
SECIM=$(echo -e "1. Evet (Film Sabitleyici + Chips Detector)\n2. Hayır (Sadece Film Sabitleyici)" | rofi -dmenu -i -p "Mikrofon Aktifleştirilsin mi?")

# --- 3. SEÇİME GÖRE ÇALIŞTIRMA ---
case "$SECIM" in
    *"Evet"*)
        # Mikrofonu aç (Unmute)
        wpctl set-mute @DEFAULT_AUDIO_SOURCE@ 0
        
        # EasyEffects Film profilini başlat (patlamaları kısma / fısıltıyı açma)
        easyeffects -l "Film_Modu" &
        
        # Python cips dedektörünü arka planda başlat
        ~/.config/awesome/sc-rofi/scripts/venv/bin/python "$SCRIPT_PATH" &
        
        notify-send -i audio-input-microphone "SC-Rofi Ses Modu" "Film Modu + Chips Detector AKTİF!"
        ;;
        
    *"Hayır"*)
        # Mikrofon kapalı kalır, sadece EasyEffects Film profilini başlatırız
        easyeffects -l "Film_Modu" &
        
        notify-send -i audio-volume-high "SC-Rofi Ses Modu" "Film Modu AKTİF (Mikrofon KAPALI)."
        ;;
        
    *)
        # Kullanıcı ESC'ye basıp çıktıysa hiçbir şey yapma
        exit 0
        ;;
esac
