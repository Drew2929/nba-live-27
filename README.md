# NBA LIVE 27

Settings, lighting presets and custom shaders for playing a modded **NBA Live 10 (PS3, BLUS30393)** on PC in the RPCS3 emulator.

> **Bring your own game.** You must have your own copy of NBA Live 10 for PS3 and your own RPCS3 install.
> This repository contains **no game files**: no game program, no rosters, no player faces, no jerseys, no courts,
> no logos, no videos and no audio. Nothing here helps you obtain the game.
> This project is not made, endorsed or supported by Electronic Arts, the NBA, any NBA team, the NBPA or Sony.
> All names and trademarks belong to their owners.

## What is in here

| Folder | What it is |
|---|---|
| `SETTINGS-GUIDE.txt` | Best RPCS3 and lighting settings for a strong PC and for a weaker one, plus fixes for common problems (ghosting, stutter, tearing, too dark, foggy court) |
| `rpcs3/` | The per-game RPCS3 settings file, `config_BLUS30393.yml` |
| `reshade/` | ReShade set-up file, three lighting presets (RT, Low, Shadows) and four shaders written for this game: arena haze over the stands, shadow lift, local clarity and crowd shake |

## How to use it

1. Have NBA Live 10 (BLUS30393) installed and booting in RPCS3.
2. Copy `rpcs3/config/custom_configs/config_BLUS30393.yml` into the `config\custom_configs\` folder next to `rpcs3.exe`.
3. Lighting (optional): install ReShade from reshade.me for `rpcs3.exe`, choose Vulkan, and let it install its standard effects (the RT preset uses the qUINT MXAO and SSR effects, which are not included here). Then copy everything in `reshade/` next to `rpcs3.exe`.
4. In game press Home to open the ReShade menu. On a weaker PC pick `ReShadePreset_Live10_Low.ini`.
5. Read `SETTINGS-GUIDE.txt` to tune it for your PC.

## What is not here

The roster update, faces, jerseys, textures, intro videos and menu art from the full mod pack are changed game files, so they are not published.

## Licence

MIT (see `LICENSE`) for the settings, presets and the four shaders in this repository.
