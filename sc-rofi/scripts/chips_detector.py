#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
CHIPS DETECTOR (Ses Yükseltici Otomasyonu)
------------------------------------------
Bu kod mikrofonu dinler, ortamdaki gürültü seviyesini (cips yeme, hışırtı vb.)
hesaplar ve gürültü eşiği aşıldığında sistem sesini otomatik olarak artırır.
Gürültü kesildiğinde sesi eski haline getirir.
"""

import os
import time
import numpy as np
import sounddevice as sd

# ==================== AYARLAR ====================
# Ortamdaki gürültü sınırı. Bu değeri cips yerken terminal çıktısını
# izleyerek (deneme-yanılma ile) 0.03 - 0.10 arasında değiştirebilirsin.
GURULTU_ESIGI = 0.05

# Gürültü algılandığında ve bittiğinde sistem sesine uygulanacak fark.
# PipeWire (wpctl) veya PulseAudio (pactl) komutlarına iletilir.
SES_ARTIS_MIKTARI = "+20%"
SES_AZALIS_MIKTARI = "-20%"

# Durum takibi: Şu an gürültü modunda mıyız? (Başlangıçta False)
gurultu_aktif = False


def ses_isleme_fonksiyonu(indata, frames, time_info, status):
    """
    Mikrofon her yeni ses verisi yakaladığında bu fonksiyon otomatik çalışır.
    'indata' değişkeni mikrofordan gelen anlık ses dalgalarını tutar.
    """
    global gurultu_aktif

    # Gelen ses sinyalinin ortalama şiddetini (RMS) hesaplıyoruz.
    # Çıkan sonuç sesin yüksekliğine göre 0.0 ile 1.0 arasında bir sayıdır.
    ses_genligi = np.linalg.norm(indata) / len(indata)

    # 1. DURUM: Ses belirlediğimiz eşiği geçti ve ses henüz artırılmadı
    if ses_genligi > GURULTU_ESIGI and not gurultu_aktif:
        print(f"[!] Gürültü Algılandı (Şiddet: {ses_genligi:.4f}) -> Ses Yükseltiliyor.")
        
        # Sistem sesini artırma komutu (PipeWire varsayılanı)
        # Eğer PulseAudio kullanıyorsan: os.system("pactl set-sink-volume @DEFAULT_SINK@ +20%")
        os.system(f"wpctl set-volume @DEFAULT_AUDIO_SINK@ {SES_ARTIS_MIKTARI}")
        
        # Sistemin tekrar tekrar sesi açmasını önlemek için bayrağı True yapıyoruz.
        gurultu_aktif = True

    # 2. DURUM: Ses eşiğin altına düştü ve sistem şu an gürültü modunda
    elif ses_genligi < (GURULTU_ESIGI - 0.01) and gurultu_aktif:
        print(f"[*] Ortam Tekrar Sessiz (Şiddet: {ses_genligi:.4f}) -> Ses Sıfırlanıyor.")
        
        # Sistem sesini eski seviyesine kısma komutu
        os.system(f"wpctl set-volume @DEFAULT_AUDIO_SINK@ {SES_AZALIS_MIKTARI}")
        
        # Durumu normale sıfırlıyoruz.
        gurultu_aktif = False


def ana_calistirici():
    """
    Mikrofon akışını başlatan ve programı açık tutan ana fonksiyon.
    """
    print("=== Chips Detector Başlatıldı ===")
    print(f"Eşik Değeri: {GURULTU_ESIGI}")
    print("Çıkmak için CTRL+C yapabilirsin.\n")

    try:
        # InputStream mikrofonu dinlemeye başlar ve verileri ses_isleme_fonksiyonu'na aktarır.
        with sd.InputStream(callback=ses_isleme_fonksiyonu):
            while True:
                # Programın kapanmaması için küçük bir döngü uyutması
                time.sleep(1)
    except KeyboardInterrupt:
        print("\nChips Detector durduruldu.")
    except Exception as hata:
        print(f"Hata oluştu: {hata}")

if __name__ == "__main__":
    ana_calistirici()
