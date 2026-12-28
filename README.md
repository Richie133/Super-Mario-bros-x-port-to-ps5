# SMBX 1.3 • Intro Run

**Godot prototype for a proposed PS5 port.** This repository runs on desktop in Godot 4.8. It contains no PS5 executable, installable package, or console SDK.

Open project.godot in Godot 4.8 and press F5. Reach the red flag at the right edge of the original title-screen course. Hold jump for height and run before leaping across the large gaps. Falling resets the run.

| Action | PlayStation layout | Keyboard |
| --- | --- | --- |
| Move | D-pad or left stick | Left / Right |
| Jump or replay after finishing | Cross | Space |
| Run | Hold Square | Hold Shift |
| Pause / resume | Options | Esc |
| Restart | Triangle | R |

Controller labels assume standard Godot mappings. Physical DualSense and console testing remain pending.

## Port status

Based on [SMBX legacy source](https://github.com/smbx/smbx-legacy-source). The included intro.lvl is the supplied release 63 file. The MIT notice is preserved in LICENSE.

- level.gd adapts the opening portion of modMain.bas OpenLevel for line-oriented releases 63–65. Only the included level is tested. It reads the first section bounds, player one spawn, blocks and NPC positions, skipping background objects.
- main.gd adapts the small player's dimensions, gravity, speed limits, jump duration and running jump boost from modMain.bas and modPlayer.bas. Collision, slope movement, one-way platforms, artwork, timer and finish flag are prototype implementations.
- The course has 489 blocks and 51 NPC records. Selected collectible IDs become 19 pickups. Other NPCs are inactive. The original graphics and audio packs are absent.
- Still missing are full character and enemy behavior, power-ups, block contents, multiple sections, layers, events, warps, world maps, editor, multiplayer, saves and full episode support.

## Verification

From the project directory run

    godot --headless --quit-after 5
    godot --headless -s tests.gd

The second command checks level records, spawn, walking, pickup, fall reset and a complete input replay. Tested on Godot 4.8 stable on Linux. No rendering or hardware certification is implied.

## Console work remaining

A licensed developer or porting partner must integrate a compatible PS5 Godot export template and SDK in a private environment. Include *.lvl in the non-resource export filter. Validate controller assignment and disconnects, suspend/resume, display scaling, frame pacing and packaging on development hardware. Keep private platform code, keys and credentials out of this public repository.

[Godot console support](https://docs.godotengine.org/en/stable/tutorials/platform/consoles.html) · [PlayStation Partners](https://partners.playstation.net/)
