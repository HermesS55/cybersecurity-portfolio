import socket
import datetime
kapi = socket.socket()
kapi.bind(("127.0.0.1", 2222))
# Dinleyeceğimiz ve kapımızı koyduğumuz IP ve Port.
kapi.listen()
# Kapıyı ziyaretçilere açıyoruz.
print("Bekliyorum...")
while True:                    # İçeride başlayan satırları tekrar tekrar çalıştırır.
    baglanti, adres = kapi.accept() # Ziyaretçiye konuşma hattı açıyoruz.
    zaman = datetime.datetime.now()
    print("Biri geldi:", adres)
    try:
        baglanti.send(b"Kullanici adi: ")
        kullanici = baglanti.recv(1024)
        baglanti.send(b"Sifre: ")
        sifre = baglanti.recv(1024)
        with open("honeypot.log", "a") as dosya: # Loga Adres, Zaman, Veri bilgilerini kaydeder.
            dosya.write(f"Adres: {adres} Zaman: {zaman} Kullanici: {kullanici} Sifre: {sifre}\n")
    except ConnectionError: # Ziyaretçi bağlantıyı aniden koparırsa program çökmesin.
        print("Baglanti koptu:", adres)
    finally:
        baglanti.close()
