import socket
from tcp_by_size import recv_by_size, send_with_size

port = 12351
IP = "0.0.0.0"


def main():
    srv_sock = socket.socket()
    srv_sock.bind((IP, port))

    srv_sock.listen(5)

    white_socket = srv_sock.accept()[0]
    (white_socket)
    recv_by_size(white_socket)
    send_with_size(white_socket, "GAME~white")
    recv_by_size(white_socket)

    black_socket = srv_sock.accept()[0]
    recv_by_size(black_socket)
    send_with_size(black_socket, "GAME~black")
    recv_by_size(black_socket)

    send_with_size(white_socket, "STAR")

    def check_if_ended(data, socket1, socket2):
        if data == "WILO":
            socket1.close()
            socket2.close()
            print "game ended"
            return True
        return False

    to_brake = False
    while True:
        if to_brake:
            break
        data = recv_by_size(white_socket)
        if check_if_ended(data, white_socket, black_socket):
            break
        send_with_size(black_socket, "UPDT" + data[4:])
        while list(data)[-1] == "1":
            data = recv_by_size(white_socket)
            if check_if_ended(data, white_socket, black_socket):
                to_brake = True
                break
            send_with_size(black_socket, "UPDT" + data[4:])

        if to_brake:
            break

        data = recv_by_size(black_socket)
        if check_if_ended(data, white_socket, black_socket):
            break
        send_with_size(white_socket, "UPDT" + data[4:])
        while list(data)[-1] == "1":
            data = recv_by_size(black_socket)
            if check_if_ended(data, white_socket, black_socket):
                to_brake = True
                break
            send_with_size(white_socket, "UPDT" + data[4:])


if __name__ == '__main__':
    main()
