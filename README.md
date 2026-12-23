# SM64 Xbox 360 – HD texture patcher

A small Python script that adds **HD texture support** to an Xbox 360 build of the
`sm64-port` Super Mario 64 port. You run it on your own computer with your own files and
it writes a `game/` folder you copy to your console.

**This repository contains no game files.** No ROM, no `.xex`, no textures, no HD pack.
It contains only the patcher script and the (hand-written) loader code. Please keep it that way.

## What you need

| Item | Where from |
|---|---|
| Python 3.8+ with `pip install numpy pillow pycryptodome` | python.org |
| **Your own** `sm64.xex` (the exact build below) | You supply it |
| The *SM64 Reloaded* HD pack (`...-sm64ex-hd.zip`, PNG version) | [GhostlyDark/SM64-Reloaded](https://github.com/GhostlyDark/SM64-Reloaded/releases) – or the script downloads it for you |

Supported `sm64.xex`:

```
SHA-256  6c94702a7096dcc5e048e0eaeefd2d939ccfc6502d241458c805d4c97f67f7c8
```

The patch uses fixed addresses, so it only fits that exact build. A different build is refused
with a message instead of being patched wrongly. (Support for other builds would need their own
address list.) A ROM is **not** needed: the textures are already inside the `.xex`.

## Use

1. Put `make_sm64_hd.py`, your original `sm64.xex` and (optionally) the HD pack `.zip` in one folder.
2. `python make_sm64_hd.py`
3. Copy `game/sm64.xex` **and** the `game/hdtex/` folder into your game folder on the console
   (the two must sit side by side). Keep a backup of your old `sm64.xex`.

Options: `--xex PATH`, `--pack PATH` (zip or folder), `--out DIR`, `--max-scale 1..4`
(`2` makes the textures four times smaller in memory/disk if 4x is too slow), `--yes`.

To go back to the normal look, delete the `hdtex` folder or put the old `sm64.xex` back.

## How it works

The game has one function that uploads every texture to the GPU. The patch redirects it to a
~560-byte loader (`src/hd_texture_loader.s`). The loader hashes the original pixels, looks for
`game:\hdtex\<hash>.bin`, and – if the file exists and is valid – uploads that bigger picture instead.
Any missing or damaged file falls back to the original texture, so a bad file can't break the game.
The script decrypts the `.xex` (it only handles files encrypted with the development key, as
homebrew builds are), converts the HD pictures to the loader's format, writes the loader in, and
recomputes the file's checksums.

## Not covered yet

The dialog font, and a few menu items, stay original. Textures that the game loads in an unusual
way also stay original.

## Legal

This project is not affiliated with or endorsed by Nintendo or Microsoft. "Super Mario 64" and
"Xbox 360" are trademarks of their owners. Don't upload game files or converted textures anywhere.
This is not legal advice. The code in this repository is MIT licensed; the HD pack has its own
licence from its author.
