# GPO Race Reroll

Auto race reroll for Grand Piece Online (Roblox). It clicks reroll, reads your race off the screen and stops when you get the one you want.

**[Download the latest version](https://github.com/soapmapmul/gpo-race-reroll/releases/latest)** (Windows 10/11)

[Русская версия](README.ru.md)

> Every roll spends a race reroll, and the very first click replaces your current race.
> This is an autoclicker, so your account can be banned for it. Use it at your own risk.

## Setup

1. Unzip the archive into its own folder and run the exe.
2. In GPO, open Customization → race reroll. Don't move the game window after that.
3. Press **Reroll button**, then click the reroll button in the game. This is a real click and may spend a reroll.
4. Drag the orange frame over the "You are a ..." text. The **RACE:** line should show your current race.
5. Tick the races you want to stop on. If one is missing, type its name and press **Add**. Leave **+ Extra click** alone, it isn't needed.
6. Press F5.

| Key | Action |
|---|---|
| F5 | start / stop |
| F4 | show / hide the frame |
| F8 | quit |

## How it behaves

- It stops and beeps when it lands on a ticked race.
- It also stops if it can't read the race, instead of rolling it away.
- It presses Reroll in the "Are you sure you want to reroll your ... race?" dialog by itself, but only if that race is not ticked. **It will roll away Cyborg and Dullahan unless you tick them.**

## Troubleshooting

- **Always shows "???":** move the frame so that only the race text is inside it. Check that English is installed in Windows (Settings → Time & language → Language & region).
- **"text did not change":** increase the delay after the click.
- **Windows warns about an unknown publisher:** the exe is not signed. You can read the code and build it yourself.

## How it reads the race

The game writes races in the Finger Paint font. The program compares the name on screen with pictures of all 8 races in that font, so it doesn't guess letter by letter. If nothing matches clearly, it falls back to Windows OCR, and if that fails too, it stops.

## What it does on your computer

It reads the screen and moves the mouse. It does not touch game memory or use the network. It writes two files next to itself: `reroll.ini` (settings) and `rolls.txt` (roll history).

## Building from source

You need [AutoHotkey v2](https://www.autohotkey.com/). Run `reroll.ahk` directly, or build an exe with Ahk2Exe.

Tests: `AutoHotkey64.exe /ErrorStdOut test_match.ahk`

New race in the game? Add it to `RACES` in `tools/make_templates.py` and to `KNOWN_RACES` in `reroll.ahk`, then run the script with [FingerPaint-Regular.ttf](https://fonts.google.com/specimen/Finger+Paint).

## License

MIT. Text recognition uses [OCR](https://github.com/Descolada/OCR) by Descolada, also MIT. Race pictures are drawn with [Finger Paint](https://fonts.google.com/specimen/Finger+Paint) (SIL Open Font License). This project is not affiliated with Roblox or the developers of Grand Piece Online.
