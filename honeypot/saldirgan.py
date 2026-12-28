import socket
hat = socket.socket()
hat.connect(("127.0.0.1", 2222))
for i in range(2):
    soru = hat.recv(1024).decode()
    cevap = input(soru)
    hat.send(cevap.encode())
hat.close()