# Resource Arrows

A Dome Keeper 5 mod: arrows at the edge of your screen point to the resources you found and left behind.

**[Get it on the Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3865237800)**

![Resource Arrows](workshop/cover.png)

It points to:

- iron, water and cobalt still in the rock
- mined resources, gadgets and other items lying around
- caves that still have something in them
- chambers you have not emptied yet

Only things that have already been uncovered get an arrow, never hidden things. Arrows are hidden while you are in the dome. In split screen every player gets their own.

Works on its own in solo, split screen and online co-op. Visual only: it changes no game rules or saves.

## Install

Dome Keeper 5 currently loads mods only on its staging version: in Steam, right-click the game > Properties > Betas > `staging`.

Then subscribe on the [Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3865237800), or by hand:

1. Run `python build.py`.
2. Create a `mods` folder beside `domekeeper.exe` and put `dist/Dakine135-ResourceArrows.zip` in it, still zipped.
3. Start the game, enable the mod in the Modding menu, and restart if asked.

In online co-op every player needs the same mods and versions enabled.
Turn this mod off to play Prestige. It replaces OffScreenResourceIndicators; do not use both.

## Settings

Edit `%APPDATA%\Godot\app_userdata\Dome Keeper\mod_configs\Dakine135-ResourceArrows\default.json` and restart the game.

- `show_ore`, `show_drops`, `show_caves`, `show_chambers`: turn a group on or off
- `hide`: single kinds to hide, e.g. `"sand, PortalCave"` (the game calls cobalt "sand")

Size, reach and merging are at the top of `resource_arrows.gd`.

## Credits and licence

Based on [OffScreenResourceIndicators](https://github.com/abevol/Abevol-OffScreenResourceIndicators) by Abevol, which continues the original by Gelulacus. See [CREDITS.md](mods-unpacked/Dakine135-ResourceArrows/CREDITS.md) for what changed.

GPL-3.0, see [LICENSE](LICENSE).

See also [Player Labels](https://github.com/Dakine135/DomeKeeper-PlayerLabels), which shows teammates' names and depth.
