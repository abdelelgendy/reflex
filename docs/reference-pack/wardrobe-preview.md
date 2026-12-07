# Courtyard duel playtest

Ink Dojo and Jade Courtyard share the procedural fighter rig and carry the Silver Steel Katana. The raised guard and sash separate the sword, hands and clothing at gameplay distance. The duel camera follows the two fighters, leaves room for lateral movement and eases toward a committed swing. Reduced FX gives the camera a steady 65° target field of view.

[Studio place](../../builds/ReflexRivals-WardrobePreview.rbxl) · [Gameplay capture](playtest/hud-final.jpg) · [Result capture](playtest/result-final.jpg)

## Studio verification

- The test player used the on-screen controls to dodge, prepare a strike, land a hit and guard. Rematch started a fresh practice round. The duel queue could be joined and cancelled.
- During a live exchange the camera pivot travelled 5.68 studs and its field of view moved between 63.46° and 65.40°. A separate framing check sampled both fighters' heads and feet across three landscape aspect ratios and separations of 2.6 to 29 studs. All 9,060 projected samples stayed inside the viewport.
- The practice bot gives the player one second before approaching. Its opening attack can first deal damage 4.45 seconds after GO. Subsequent exchanges use its normal timing. All 30 combat and practice checks passed in Studio.
- In a timed client check, hits produced a moving slash and foot dust. Parry produced a flash and an expanding ring. Reduced FX retained the flash. All tested effects cleared within 360 ms.

The captures come from one Studio client. Physical phones and two-player network matches remain untested in this revision. Studio Output also reported an asset-type warning for ID `203785492`. Its source is unconfirmed.

[Original camera capture](playtest/before.jpg) · [Wardrobe study in Studio](playtest/wardrobe.jpg) · [Ink Dojo](catalog/outfits/ink-dojo.jpg) · [Jade Courtyard](catalog/outfits/jade-courtyard.jpg) · [Silver Steel Katana](catalog/weapons/silver-steel-katana.jpg)
