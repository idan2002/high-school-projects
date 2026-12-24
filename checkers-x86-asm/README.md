# Checkers in x86 Assembly (2019)

> **Archived high-school project.** I wrote this in 10th grade (2019) as my final assembly project in the cyber major at Herzog High School, Kfar Saba. The code is kept exactly as I submitted it and it does not reflect how I write code today.
>
> No AI was used in the making of this project. Stack Overflow, however, was used extensively.

![Gameplay](media/demo.gif)

A two-player checkers game for DOS, written in 16-bit x86 assembly (TASM, IDEAL mode), about 1,350 lines. Both players share one computer and play with the mouse. ([Full video](media/demo.mp4), filmed off the screen with a phone.)

## Design highlights

- **Bit-encoded board.** The 8x8 board is a 64-byte array, and each square is a set of flags: bit 1 square color, bit 2 black piece, bit 3 white piece, bit 4 king, bit 5 "legal destination". Checking "is there any black piece here, man or king" is a single `and` plus one test.
- **Asynchronous mouse.** A handler registered with the DOS mouse driver (`int 33h`) runs on left-button release, converts the click's x/y to a square number and checks whether the click is legal for the current step of the turn.
- **Graphics.** VGA mode 13h, drawing squares, pieces, kings and red move highlights pixel by pixel.
- **Redraw only what changed.** The first version redrew the whole board every loop. I changed it to redraw only the squares a move touches, because a full redraw was slow.
- **Stack-passed parameters.** Most procedures take their arguments on the stack and read them through `bp`, instead of using many global variables.

## How to run

You need [DOSBox](https://www.dosbox.com/) and Turbo Assembler (TASM + TLINK).

The game is 16-bit real-mode DOS code that uses VGA graphics and a DOS mouse driver. 64-bit Windows can't run 16-bit DOS programs, so DOSBox emulates the whole PC: by default a 386/486-class CPU, a VGA-compatible card and the mouse.

```
tasm /zi checkers.asm
tlink /v checkers.obj
checkers
```

White moves first: click a white piece, then one of the squares marked in red. The game announces the winner when one side has no pieces left.

## Files

- `checkers.asm`: the game.
- `docs/project-report-he.md`: my original project report in Hebrew (procedure list and explanation of the solution).
- `media/`: a short gameplay clip and GIF.
