sayac = 0
admin_sayac = 0

with open("honeypot.log", "r") as dosya:
    for satir in dosya:
        if "Kullanici: b'root'" in satir:
            sayac = sayac + 1
        if "Kullanici: b'admin'" in satir:
            admin_sayac = admin_sayac + 1
print("root denemesi:", sayac) 
print("Admin denemesi:", admin_sayac)