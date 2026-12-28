# Credits and licence

Resource Arrows is free software under the GNU General Public License v3.0, see `LICENSE`.
Its complete source is this folder.

The arrows (`resource_arrows.gd`, `resource_targets.gd`) and the pictures in
`resource_icons` are based on **OffScreenResourceIndicators** 1.1.4 by **Abevol**
(https://github.com/abevol/Abevol-OffScreenResourceIndicators, GPL-3.0),
which continues the original mod by **Gelulacus**.

Changed on 2026-12-28 by Dakine135 for Dome Keeper 5:

- drawn on each player's own screen instead of inside the world, so split screen works
- reads the state of caves, chambers and items instead of extending the game's scripts
- arrows of the same kind that would overlap are merged; hidden inside the dome
- one short "hide" setting instead of a switch for each kind
