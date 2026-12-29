<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">Battle City</h1>

*Battle City* is Namco's tank game from 1985: protect the eagle at the bottom of the screen,
and destroy twenty enemy tanks per stage before they get to it. This is about the arcade
version, *VS. Battle City*, which starts with a coin.

An emulator plays it. What this adds is a launcher that starts it like any other game: from
the app menu, with its own icon, in full screen, and with a coin slot and controls for two
players on one keyboard. There is a script for Linux, and a Nix package with modules for
NixOS and Home Manager.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows and macOS](#windows-and-macos)
- [Playing](#playing)
- [What the script does](#what-the-script-does)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself. It is not in the git repository; the zip version of this project has the
`.nes` file in the folder `Game`. Any of these three works; each one is inside the one above it:

| File | SHA-256 |
| --- | --- |
| `Battle-City_Arcade_EN.zip` | `4358bd201ca40b5943c09d1189426cfdd270cc4481e116f19993b0e797aa1f48` |
| `vsbattlecity.zip` | |
| `VS. Battle City (1985)(Namco).nes` | `e269b815830580c5904eef0a12b1c6b46fe1685e6a3a14f059255f356236a2cb` |

The game is also still sold, ready to play without any of this:
[Arcade Archives VS. BATTLE CITY](https://www.nintendo.com/us/store/products/arcade-archives-vs-battle-city-switch/)
for Nintendo Switch is this arcade version, and
[NAMCO MUSEUM ARCHIVES Vol 2](https://store.steampowered.com/app/1254620/) on Steam has the
one for the home console.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/battle-city -- install ~/Downloads/Battle-City_Arcade_EN.zip
nix run github:KaleniG/battle-city
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.battle-city = {
  url = "github:KaleniG/battle-city";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.battle-city.nixosModules.default ];
programs.battle-city.enable = true;
```

or, with Home Manager:

```nix
imports = [ inputs.battle-city.homeManagerModules.default ];
programs.battle-city.enable = true;
```

Rebuild, then add the game itself once:

```sh
battle-city install ~/Downloads/Battle-City_Arcade_EN.zip
```

After that, *Battle City* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/battle-city";`, or
`nix run path:. -- install` and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.battle-city = {
  gameFolder = null;  # where the game and its settings go; e.g. "$HOME/Games/BattleCity"
                      # null: ~/.local/share/battle-city
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.battle-city`.

## Debian, Ubuntu, Mint

```sh
sudo apt install retroarch unzip curl
```

Then, in the folder with this README:

```sh
./battle-city install    # with the game's file behind it, if it is not in Game or Downloads
./battle-city menu    # adds it to your app menu
./battle-city         # starts it
```

The first command also downloads Mesen, the RetroArch core this needs (1 MB, from RetroArch's
own server), if you don't have it.

## Fedora

```sh
sudo dnf install retroarch unzip curl
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S retroarch libretro-mesen unzip
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install RetroArch, `unzip` and `curl`. Then use the same three commands as for
[Debian](#debian-ubuntu-mint). To use another RetroArch or a core that is somewhere else, set
`RETROARCH` to the program and `BATTLECITY_CORE` to the core's `.so` file.

## Windows and macOS

The script isn't for these, but you don't need it. Get [Mesen](https://www.mesen.ca/), or
[RetroArch](https://www.retroarch.com/) with the core Mesen, unpack the `.nes` file and open
it. The controls are then the emulator's own; look for *Insert Coin* in its settings. Not
tested here.

## Playing

| | Player 1 | Player 2 |
| --- | --- | --- |
| Insert a coin | 5 | |
| Start | 1 | 2 |
| Drive | Arrow keys | W, A, S, D |
| Shoot | X or right Ctrl | F or G |

**Alone:** press 5, then 1. **In twos:** press 5 twice, then 2.

**Escape** quits, **F11** leaves full screen, and **F1** opens RetroArch's menu, where all of
this can be changed. Gamepads should work too (RetroArch knows most of them); the first one
is player 1, and its left trigger inserts a coin.

The arcade machine doesn't keep its high scores. To save the moment you are in, press F2; F4
goes back to it.

All commands:

```
battle-city                  start the game
battle-city install [FILE]   use this game file, a .zip or a .nes
battle-city menu             add the game to the app menu (not needed on NixOS)
battle-city status           show what is installed where
```

To keep the game somewhere else, set `BATTLECITY_DIR` to that folder, or `gameFolder` on
[NixOS](#nixos).

To remove everything, delete `~/.local/share/battle-city` and, if you used `menu`, also
`~/.local/share/applications/battle-city.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/battle-city.png`.

## What the script does

It unpacks the game to `~/.local/share/battle-city` and starts it with RetroArch. The
settings are in the same place, so they don't mix with a RetroArch you use for other games.
The first time, it writes these, and after that you can change them in RetroArch's menu:

- Full screen, with sharp pixels: the picture is enlarged by whole numbers only.
- The keys above. RetroArch's own shortcuts on letters are off, or player 2 would rewind or
  reset the game while driving.
- No list of recently played games.

It uses the core Mesen. The machine this ran on, Nintendo's *VS. System*, is a NES with a
coin slot and other colors. Nestopia, the NES core most distributions have, shows this game
in the wrong colors (black turns green), and one press on the coin key counts several times.

Tested in December 2026 with RetroArch 1.22 on NixOS, Arch and Fedora 43, and 1.20 on
Debian 13.

## If something doesn't work

- **"the RetroArch core Mesen is missing":** run `./battle-city install` again, with the
  game's file. It downloads the core if it isn't there.
- **The keys are wrong after changing them:** delete
  `~/.local/share/battle-city/config/retroarch/retroarch.cfg`; the script writes a new one.
- **To see what RetroArch says:** `retroarch -v -L <core> <game>`, with the paths that
  `./battle-city status` shows.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- *Battle City* and its pictures, including the tank in `icon.png`: © 1980, 1985 Namco (now
  Bandai Namco). This project has nothing to do with Bandai Namco or Nintendo. Please don't
  upload the game here or ask for it in the issues.

`./make-zip Battle-City_Arcade_EN.zip` packs this project together with the game into a zip in
`dist/`, for your own computers (needs `zip`).
