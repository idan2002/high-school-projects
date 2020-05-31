import pygame
import socket
from tcp_by_size import recv_by_size, send_with_size
import sys
import time

# window.blit

# the starting postion data
# 0 = white square
# 1 = black square with white men
# 2 = black square with black men
# 3 = empty black square
# 10 = black square with black king
# 20 = black square with white king
# 30 = singed empty black square

board = [
    [0, 1, 0, 1, 0, 1, 0, 1],
    [1, 0, 1, 0, 1, 0, 1, 0],
    [0, 1, 0, 1, 0, 1, 0, 1],
    [3, 0, 3, 0, 3, 0, 3, 0],
    [0, 3, 0, 3, 0, 3, 0, 3],
    [2, 0, 2, 0, 2, 0, 2, 0],
    [0, 2, 0, 2, 0, 2, 0, 2],
    [2, 0, 2, 0, 2, 0, 2, 0]
]

screen = 0
color = "white"
selected_square = None


class square:
    def __init__(self, num, x, y, ):
        self.num = num
        self.x = x
        self.y = y

    def draw(self):

        def draw_king():
            pygame.draw.line(screen, singed_color, (self.x + 15, self.y + 16), (self.x + 85, self.y + 16), 4)
            pygame.draw.line(screen, singed_color, (self.x + 15, self.y + 83), (self.x + 85, self.y + 83), 4)
            pygame.draw.line(screen, singed_color, (self.x + 16, self.y + 15), (self.x + 16, self.y + 85), 4)
            pygame.draw.line(screen, singed_color, (self.x + 83, self.y + 15), (self.x + 83, self.y + 85), 4)

        white = (144, 238, 144)  # (255, 255, 255)
        black = (0, 128, 0)
        black_man = (248, 248, 255)
        white_man = (255, 0, 0)
        singed_color = (255, 255, 0)
        king_color = (255, 255, 0)
        if self.num == 0:
            pygame.draw.line(screen, white, (self.x, self.y + 50), (self.x + 99, self.y + 50), 100)
        elif self.num == 30:
            pygame.draw.line(screen, singed_color, (self.x, self.y + 2), (self.x + 99, self.y + 2), 4)
            pygame.draw.line(screen, singed_color, (self.x, self.y + 98), (self.x + 99, self.y + 98), 4)
            pygame.draw.line(screen, singed_color, (self.x + 1, self.y + 1), (self.x + 1, self.y + 100), 4)
            pygame.draw.line(screen, singed_color, (self.x + 97, self.y + 1), (self.x + 97, self.y + 100), 4)

        else:
            pygame.draw.line(screen, black, (self.x, self.y + 50), (self.x + 99, self.y + 50), 100)
            if self.num == 1 or self.num == 10:
                pygame.draw.line(screen, black_man, (self.x + 15, self.y + 50), (self.x + 85, self.y + 50), 70)
                if self.num == 10:
                    draw_king()


            elif self.num == 2 or self.num == 20:
                pygame.draw.line(screen, white_man, (self.x + 15, self.y + 50), (self.x + 85, self.y + 50), 70)
                if self.num == 20:
                    draw_king()

    # return list with all the square that this square can move to
    def get_possible_move(self):
        if self.num == 0 or self.num == 3 or self.num == 30 or (color == "white" and str(self.num)[-1] == "2") or \
                (color == "black" and str(self.num)[-1] == "1"):
            return None

        moves = []
        # check down move
        if self.num == 1 or self.num == 10 or self.num == 20:
            down_left_square = get_square(self.x - 100, self.y + 100)
            down_right_square = get_square(self.x + 100, self.y + 100)

            # check down left move
            if down_left_square is not None and str(down_left_square.num)[0] != str(self.num)[0]:
                if down_left_square.num == 3:
                    moves.append(down_left_square)
                else:
                    down_left_square2 = get_square(self.x - 200, self.y + 200)
                    if down_left_square2 is not None and down_left_square2.num == 3:
                        moves.append(down_left_square2)

            # check down right move
            if down_right_square is not None and str(down_right_square.num)[0] != str(self.num)[0]:
                if down_right_square.num == 3:
                    moves.append(down_right_square)
                else:
                    down_right_square2 = get_square(self.x + 200, self.y + 200)
                    if down_right_square2 is not None and down_right_square2.num == 3:
                        moves.append(down_right_square2)

        # check up move
        if self.num == 2 or self.num == 10 or self.num == 20:
            up_left_square = get_square(self.x - 100, self.y - 100)
            up_right_square = get_square(self.x + 100, self.y - 100)

            # check up left move
            if up_left_square is not None and str(up_left_square.num)[0] != str(self.num)[0]:
                if up_left_square.num == 3:
                    moves.append(up_left_square)
                else:
                    up_left_square2 = get_square(self.x - 200, self.y - 200)
                    if up_left_square2 is not None and up_left_square2.num == 3:
                        moves.append(up_left_square2)

            # check up right move
            if up_right_square is not None and str(up_right_square.num) != str(self.num)[0]:
                if up_right_square.num == 3:
                    moves.append(up_right_square)
                else:
                    up_right_square2 = get_square(self.x + 200, self.y - 200)
                    if up_right_square2 is not None and up_right_square2.num == 3:
                        moves.append(up_right_square2)

        return moves


# change the type of the squares from int to square
def board_int_to_square():
    global board
    y = 0
    for line in board:
        x = 0
        for square_num in xrange(8):
            line[square_num] = square(line[square_num], x, y)
            x += 100
        y += 100


def check_if_ended():
    black_win = True
    white_win = True
    for line in board:
        for square in line:
            if square.num == 1 or square.num==10:
                black_win = False
                break

    for line in board:
        for square in line:
            if square.num == 2 or square.num==20:
                white_win = False
                break

    if black_win:
        return "black"
    elif white_win:
        return "white"
    return None


# draw the full board
def draw_board():
    global board
    for line in board:
        for square in line:
            square.draw()


# get the square object by x,y
def get_square(x, y):
    global board
    x = x / 100
    y = y / 100
    if (8 > y > -1 and 8 > x > -1):
        return board[y][x]
    else:
        return None


def check_if_singed():
    global board
    for line in board:
        for square in line:
            if square.num == 30:
                return True
    return False


def main():
    global screen
    global color
    global selected_square
    last_moved_square = None

    try:
        IP = sys.argv[1]
    except(IndexError):
        IP = "127.0.0.1"

    port = 12351

    # connect to server
    my_socket = socket.socket()
    my_socket.connect((IP, port))

    send_with_size(my_socket, "JOIN")
    color = recv_by_size(my_socket).split("~")[1]
    send_with_size(my_socket, "ACKN")
    my_turn = False

    # if you play as the white player waite for the server to start
    if color == "white":
        print "waiting for the other player to join"
        recv_by_size(my_socket)
        my_turn = True

    # crate board
    board_int_to_square()

    # start pygame
    pygame.init()

    # create the screen
    screen = pygame.display.set_mode((800, 800))
    draw_board()
    pygame.display.update()

    # writing to screen
    font = pygame.font.SysFont(None, 25)

    def write_on_screen(msg, cord):
        get_square(cord[0] / 100 * 100, cord[1] / 100 * 100).draw()
        screen_text = font.render(msg, True, (255, 255, 0))
        screen.blit(screen_text, cord)
        pygame.display.update()

    write_on_screen("your color: " + color, [350, 0])
    write_on_screen("turn: " + color, [0, 0])

    # game loop
    running = True

    while running:
        if check_if_ended() is not None:
            font = pygame.font.SysFont(None, 50)
            if color == check_if_ended():
                screen_text = font.render("winner", True, (255, 255, 255))
                screen.blit(screen_text, [300, 400])
                pygame.display.update()
                send_with_size(my_socket, "WILO")
            else:
                screen_text = font.render("loser", True, (255, 0, 0))
                screen.blit(screen_text, [300, 400])
                pygame.display.update()

            my_socket.close()
            time.sleep(5)
            break

        events = pygame.event.get()
        if my_turn:
            for event in events:
                if event.type == pygame.QUIT:
                    running = False

                # mouse click
                if event.type == pygame.MOUSEBUTTONUP:
                    x, y = pygame.mouse.get_pos()
                    # change x and y to the square num
                    x = x / 100 * 100
                    y = y / 100 * 100

                    # if the player already selected a men to move with
                    if check_if_singed():
                        selected_square_to_move = get_square(x, y)
                        if selected_square_to_move.num == 30:
                            selected_square_to_move.num = selected_square.num
                            if color == "white" and y == 700:
                                selected_square_to_move.num = 10
                            if color == "black" and y == 0:
                                selected_square_to_move.num = 20
                            selected_square_to_move.draw()

                            selected_square.num = 3
                            selected_square.draw()

                            # clear singed
                            for line in board:
                                for square in line:
                                    if square.num == 30:
                                        square.num = 3
                                        square.draw()

                            my_turn = False

                            # check if the player ate
                            if (selected_square.y / 100 + selected_square_to_move.y / 100) / 2.0 == \
                                    (selected_square.y / 100 + selected_square_to_move.y / 100) / 2:
                                eaten_square = get_square((selected_square.x + selected_square_to_move.x) / 2, \
                                                          (selected_square.y + selected_square_to_move.y) / 2)

                                eaten_square.num = 3
                                eaten_square.draw()
                                last_moved_square = selected_square_to_move

                                # check if the turn ended
                                if selected_square_to_move.get_possible_move():
                                    for square_to_move in selected_square_to_move.get_possible_move():
                                        if (square_to_move.y + selected_square_to_move.y) / 2 % 100 == 0:
                                            my_turn = True

                            to_send = "MOVE~%s~%s~%s~%s~%s~" % (
                                selected_square.x, selected_square.y, selected_square_to_move.x,
                                selected_square_to_move.y, selected_square_to_move.num)
                            if my_turn:
                                to_send += "1"
                            else:
                                to_send += "0"
                            send_with_size(my_socket, to_send)

                            selected_square = None

                            if not my_turn:
                                if color == "white":
                                    write_on_screen("turn: black", [0, 0])
                                else:
                                    write_on_screen("turn: white", [0, 0])


                    # if the player in the first move of the turn
                    else:
                        # draw paths
                        selected_square = get_square(x, y)
                        squares_to_move = selected_square.get_possible_move()
                        # if (last_moved_square is not None and last_moved_square == selected_square)\
                        #         or last_moved_square is None:

                        if squares_to_move is not None:
                            # if the men have possible move
                            for square in squares_to_move:
                                square.num = 30
                                square.draw()

                # update the screen
                pygame.display.update()

        else:
            try:
                my_socket.settimeout(0.5)
                data = recv_by_size(my_socket).split("~")
                square1 = get_square(int(data[1]), int(data[2]))
                square1.num = 3
                square1.draw()
                square2 = get_square(int(data[3]), int(data[4]))
                square2.num = int(data[5])
                square2.draw()
                if (square1.y / 100 + square2.y / 100) / 2.0 == (square1.y / 100 + square2.y / 100) / 2:
                    eaten_square = get_square((square1.x + square2.x) / 2, (square1.y + square2.y) / 2)
                    eaten_square.num = 3
                    eaten_square.draw()

                if data[6] == "0":
                    write_on_screen("turn: " + color, [0, 0])
                    my_turn = True

                pygame.display.update()
            except socket.error:
                pass

            for event in events:
                if event.type == pygame.QUIT:
                    running = False


if __name__ == '__main__':
    main()
