# Reflex Rivals

A touch-first Roblox sword duel set in a sunlit training courtyard. The first playable prototype starts in practice against a sparring bot. Two players in the same server can select **Duel Queue** to fight each other.

## Open the prototype

[Download the Studio place](https://github.com/abdelelgendy/reflex/raw/refs/heads/main/builds/ReflexRivals-WardrobePreview.rbxl). Open it in Roblox Studio and press **Play**. The court, fighters, and HUD appear during play. For a local duel, launch **Server & Clients** with two clients and select **Duel Queue** in both windows.

| Action | On a phone | On desktop |
| --- | --- | --- |
| Approach or orbit | Left stick | WASD |
| Timing strike | Hold Attack and release in the marked band | Hold and release the left mouse button |
| Parry | Tap Parry just before contact | F |
| Counter | Tap Attack when it becomes Counter | Click during the counter prompt |
| Dodge | Tap Dodge while moving, or from rest to step back | Space |

## Work from source

With Rojo 7 installed, run `rojo build default.project.json -o builds/ReflexRivals-WardrobePreview.rbxl` from the repository root to rebuild the place. On macOS, run `./Start-Rojo.command` for live editing and connect the Rojo plugin to `127.0.0.1:34921` in the existing Studio window.

The server owns movement, timing, damage, counter windows, and results. Combat tuning is in [Config.lua](src/shared/Config.lua). The deterministic rule checks in [Run.lua](tests/Run.lua) run when the server starts in Studio and report to Output.

## Art and design

- [Current combat HUD, results screen, individual UI parts and motion frames](docs/ui-kit/)
- [Studio playtest and camera framing](docs/reference-pack/wardrobe-preview.md)
- [Visual reference pack, wardrobe catalog, transparent UI and individual animation frames](docs/reference-pack/)
- [Game design document](docs/Reflex_Rivals_GDD_v0_1.md)
- [Parry frames, particle shapes, asset silhouettes, and touch HUD](docs/art/parry-studies.jpg)
- [Contact timing reference](docs/art/attack-timeline.png)

The figures are concept references. The build uses procedural fighter rigs and pooled effects. Production animation and uploaded sound assets, precision strikes, clashes, and device/network playtesting are pending.
