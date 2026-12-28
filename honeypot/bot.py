import random
import socket

adlar = ["root", "admin", "test", "ubuntu", "oracle"]
sifreler = ["123456", "admin", "toor", "password", "qwerty"]

for i in range(200):
    hat = socket.socket()
    hat.connect(("127.0.0.1", 2222))
    hat.recv(1024)
    hat.send(random.choice(adlar).encode())
    hat.recv(1024)
    hat.send(random.choice(sifreler).encode())
    hat.close()
print("Bitti")