# Online Checkers in Python (2020)

> **Archived high-school project.** I wrote this in 11th grade (2020) as my final networking project in the cyber major at Herzog High School, Kfar Saba. The code is kept exactly as I submitted it and it does not reflect how I write code today.
>
> No AI was used in the making of this project. Stack Overflow, however, was used extensively.

![Two clients playing over the network](media/demo.gif)

A two-player checkers game played over the network: each player runs a pygame client, and a small TCP server pairs them up, decides who starts and relays every move to the other side.

## Design highlights

- **My own application protocol.** Text messages with `~`-separated fields, sent over TCP with a length prefix (`tcp_by_size.py`):
  - `JOIN` (client to server): ask to join a game.
  - `GAME~white` / `GAME~black` (server to client): your color. The first player to connect is white.
  - `ACKN` (client to server): acknowledge.
  - `STAR` (server to the white client): the second player is in, start.
  - `MOVE~x1~y1~x2~y2~piece~more` (client to server): a move, and whether the same player moves again (`1`) after a capture.
  - `UPDT~...` (server to the other client): the same fields, so the opponent's board updates.
  - `WILO` (client to server): I won, end the game.
- **Multi-capture turns.** After a capture, the client checks whether the same piece can capture again. If so it sends `more=1`, and the server keeps the turn with that player.
- **Server-side turn order.** The server alternates between the two sockets and closes both when it gets `WILO`.

## How to run

The code is Python 2 (for example `print` statements and `xrange`), with pygame.

```
python2 checkers_server.py          # listens on port 12351
python2 checkers.py <server-ip>     # first client plays white (default IP 127.0.0.1)
python2 checkers.py <server-ip>     # second client plays black
```

Click one of your pieces to see its moves highlighted, then click a highlighted square.

## Files

- `checkers.py`: the pygame client (board, move rules, drawing).
- `checkers_server.py`: the TCP server.
- `tcp_by_size.py`: helper for length-prefixed messages.
- `docs/protocol-he.md`, `docs/guide-he.md`: my original protocol document and player guide, in Hebrew.
- `media/demo.gif`: a recorded game between two clients (both screens side by side).
