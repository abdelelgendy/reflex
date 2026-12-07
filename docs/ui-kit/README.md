# Combat interface

Health, time and round state sit above the fighters. Attack, parry and dodge sit under the right thumb. The flat left pad follows a finger in two dimensions and recentres on release. Keyboard play uses a small movement hint. The result screen displays each fighter’s remaining health, with rematch as the primary action.

[Gameplay in Studio](../reference-pack/playtest/hud-final.jpg) · [Round result in Studio](../reference-pack/playtest/result-final.jpg) · [Playable place](../../builds/ReflexRivals-WardrobePreview.rbxl)

| Download | Contents |
| --- | --- |
| [Interface parts](Reflex-Rivals-UI-kit.zip) | 51 transparent PNGs and 35 editable SVGs. Includes flat pad pieces, combat glyphs, crests, health-bar parts and result controls. |
| [Motion frames](Reflex-Rivals-UI-motion.zip) | 14 sequences with 16 individual transparent frames each, 14 sprite sheets, 14 animated WebP previews and a timing manifest. |

[Art overview](preview.jpg) · [Motion overview](motion-preview.jpg)

The game draws text, panels, rings and bars at the current screen size. The client embeds the icon and world-effect atlases and provides native shapes for lower-memory devices. Combat events drive the release marker, cooldowns, counter window, damage trail and impact effects. The downloadable sheets include an additional clash study for future use.

Studio layout checks covered six landscape safe areas from 568 × 270 to 1920 × 1080. The tested buttons had at least 44 × 44 pixels of input area at rest. Visible actions stayed inside the safe area, buttons did not overlap and all tested labels fit. The result backdrop extends to the full viewport.
