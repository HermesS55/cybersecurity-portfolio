# Python Mini Honeypot

Python ile yazdığım, düşük etkileşimli küçük bir honeypot ve topladığı logları inceleyen bir analiz programı. Öğrenme amacıyla kendi bilgisayarımda kurdum ve test ettim.

## Honeypot nedir?

Honeypot, saldırganları tuzağa çekmek için kurulan sahte bir sistemdir. Gerçek bir sunucu gibi görünür. Saldırılar hakkında kontrollü bir şekilde bilgi toplamayı ve buna göre önlem almayı sağlar. Saldırganı oyalayarak dikkatini gerçek sistemden uzaklaştırabilir.

## Nasıl çalışıyor?

1. `127.0.0.1:2222` adresinde bağlantı bekler.
2. Biri bağlanınca IP adresini, portunu ve bağlantı zamanını alır.
3. Sahte bir giriş ekranı gösterip kullanıcı adı ve şifre sorar.
4. Girilen bilgileri `honeypot.log` dosyasına yazar.
5. Bağlantıyı kapatır ve yeni ziyaretçi beklemeye devam eder.

Örnek log satırı:

```
Adres: ('127.0.0.1', 50000) Zaman: 2026-12-28 10:40:00.000000 Kullanici: b'root' Sifre: b'123456'
```

## Dosyalar

| Dosya | Görevi |
|---|---|
| `honeypot.py` | Honeypot'un kendisi |
| `analiz.py` | Logdaki `root` ve `admin` denemelerini sayar |
| `saldirgan.py` | Elle deneme yapmak için hazır test aracı |
| `bot.py` | 200 rastgele giriş denemesi yapan hazır test aracı |

## Çalıştırma

Önce honeypot'u başlatın:

```
python honeypot.py
```

Başka bir terminalde botu çalıştırın, sonra logu analiz edin:

```
python bot.py
python analiz.py
```

## Test sonucu

Botla yaptığım 200 denemelik testte:

| Kullanıcı adı | Deneme sayısı |
|---|---|
| root | 43 |
| admin | 39 |

Bot kullanıcı adlarını rastgele seçtiği için aradaki fark anlamlı değildir. Bu test, kayıt ve sayma işlemlerinin çalıştığını gösterir.

## Sınırları

- **Gerçek SSH değildir.** SSH bağlantıyı şifreler ve bu program SSH protokolünü bilmez. Bu yüzden kullanıcı adı ve şifre düz yazıyla sorulur. Gerçek bir SSH istemcisi bu ekranda giriş yapamaz.
- **Komutları kaydetmez.** Düşük etkileşimlidir, saldırganın girebileceği sahte bir sistem sunmaz.
- **Aynı anda tek bağlantıyla ilgilenir.**
- **İnternete açılmadı.** Sadece kendi bilgisayarımda, benim yaptığım saldırılarla test edildi.

## Sıradaki adım

SSH protokolünü destekleyen ve saldırganın yazdığı komutları da kaydeden Cowrie honeypot'unu laboratuvar ortamında kurmak.
