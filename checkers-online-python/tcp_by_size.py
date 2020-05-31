SIZE_HEADER_FORMAT = "000000000|"  # n digits for data size + one delimiter
size_header_size = len(SIZE_HEADER_FORMAT)
TCP_DEBUG = True
import socket, struct


def __hex(s):
    cnt = 0
    for i in range(len(s)):
        if cnt % 16 == 0:
            print ""
        elif cnt % 8 == 0:
            print "    ",
        cnt += 1
        print "%02X" % int(ord(s[i])),


def recv_by_size(sock):
    str_size = ""
    data_len = 0
    while len(str_size) < size_header_size:
        _d = sock.recv(size_header_size - len(str_size))
        if _d == "":
            str_size = ""
            break
        str_size += _d
    data = ""
    if str_size != "":
        data_len = int(str_size[:size_header_size - 1])
        while len(data) < data_len:
            _d = sock.recv(data_len - len(data))
            if _d == "":
                data = ""
                break
            data += _d
    if TCP_DEBUG and str_size != "" and len(data) <= 100:
        print "\nRecv(%s)>>>%s" % (str_size, data)
    elif TCP_DEBUG and len(data) > 100:
        print "\nRecv(%s)>>>%s" % (str_size, data[:100])

    if data_len != len(data):
        data = ""  # Partial data is like no data !
    return data


def send_with_size(sock, data):
    len_data = len(data)
    data = str(len(data)).zfill(size_header_size - 1) + "|" + data
    sock.send(data)
    if TCP_DEBUG and data != "" and len(data) <= 100:
        print "\nSent(%s)>>>%s" % (len_data, data)
    elif TCP_DEBUG and data != "":
        print "\nSent(%s)>>>%s" % (len_data, data[:100])


"""
#
#
#
Binary Size by 4 bytes   from 1 to 4GB
#
#
#
"""


def send_one_message(sock, data):
    """
    Send a message to the socket.
    """
    # sock.sendall(struct.pack('!I', len(message)) + message)
    length = socket.htonl(len(data))
    sock.sendall(struct.pack('I', length) + data)
    if TCP_DEBUG and data != "" and len(data) <= 100:
        print "\nSent(%s)>>>%s" % (len(data), data)
    elif TCP_DEBUG and data != "":
        print "\nSent(%s)>>>%s" % (len(data), data[:100])


def recv_one_message(sock):
    """
    Recieve one message by two steps 4 bytes and all rest.
    """
    len_section = __recv_amount(sock, 4)
    if not len_section:
        return None
    len_int, = struct.unpack('I', len_section)
    len_int = socket.ntohl(len_int)

    # len_int, = struct.unpack('!I', len_section)

    data = __recv_amount(sock, len_int)

    if TCP_DEBUG and data != "" and len(data) <= 100:
        print "\nRecv(%s)>>>%s" % (len_int, data)
    elif TCP_DEBUG and len(data) > 100:
        print "\nRecv(%s)>>>%s" % (len_int, data[:100])

    if len_int != len(data):
        data = ""

    return data


def __recv_amount(sock, size):
    buffer = b''
    while size:
        new_bufffer = sock.recv(size)
        if not new_bufffer:
            return None
        buffer += new_bufffer
        size -= len(new_bufffer)
    # __hex(buffer)
    return buffer


"""
Unit Test Section
just for test 
"""


def main_for_test(role):
    import socket
    import time
    port = 12312
    if role == 'srv':
        s = socket.socket()
        s.bind(('0.0.0.0', port))
        s.listen(1)
        cli_s, addr = s.accept()
        data = recv_by_size(cli_s)
        print "1 server got:" + data
        send_with_size(cli_s, "1 back:" + data)
        time.sleep(3)

        print "\n\n\nServer Binary Sction\n"
        data = recv_one_message(cli_s)
        print "2 server got:" + data
        send_one_message(cli_s, "2 back:" + data)

        cli_s.close()
        time.sleep(3)
        s.close()
    elif role == 'cli':
        c = socket.socket()
        c.connect(('127.0.0.1', port))
        send_with_size(c, "ABC")

        print "1 client got:" + recv_by_size(c)
        time.sleep(3)

        print "\n\n\nClient Binary Sction\n"
        send_one_message(c, "abcdefghijklmnop")

        print "2 client got:" + recv_one_message(c)
        time.sleep(3)
        c.close()


if __name__ == "__main__":
    import sys

    if len(sys.argv) >= 2:
        main_for_test(sys.argv[1])