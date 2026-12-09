# Pathologic 2: Next Zhor Edition

A pack of mods revealing the game's beauty. It makes the picture more modern and clear without 4K textures or any new
assets: it only shows what is already in the game the way it could have looked.

The pack has eight [BepInEx](https://github.com/BepInEx/BepInEx) mods. Each of them is also released on its own, and
its README (linked below) explains in detail what it does and how to set it up. World Tuner does several things, so it
appears in every section.

## Clear view

- **DLAA** ([DLSS](https://github.com/edwvee-vibe/pathologic2-dlss)): DLSS at native resolution instead of the game's
  TAA, a sharper and cleaner image. Needs an NVIDIA RTX card and two NVIDIA libraries that are not included (see
  [Requirements](#requirements)); without them the mod adds a sharpness setting for the game's own TAA.
  **F7** settings window, **F8** switches between DLSS and the game's TAA.
- **Fog and draw distance** ([World Tuner](https://github.com/edwvee-vibe/pathologic2-world-tuner)): pushes the dense
  fog back, draws the town further and loads houses and districts from further away. On installation both are set to
  the **Enhanced** presets; on a powerful PC try **Enough fog** and **Enough far** (**F6** window). The grey filter of
  low stamina is also off by default.
- **Ambient occlusion** (World Tuner, *Render quality*): the game's SSAO at a higher quality, and a subtle occlusion
  of its own on NPC skin (faces, hands, bare bodies), which the game's SSAO never reaches, so the characters look less
  flat. Both on by default.
- **[Hair Dither Fix](https://github.com/edwvee-vibe/pathologic2-fix-hair-dither)**: makes the crawling checkerboard
  pattern on hair edges much less visible. Best with DLAA.

## Smooth animations

The game moves some things fewer times per second than it draws frames: about 30 times (its physics step) or even 5.
At a high frame rate this looks like stutter. These mods make them move every frame.

- **[Smooth NPC Walking](https://github.com/edwvee-vibe/pathologic2-smooth-npc-walking)**: walking townsfolk.
  **F10** switches the mod on and off.
- **[Smooth Combat](https://github.com/edwvee-vibe/pathologic2-smooth-combat)**: the player's block stance and
  ragdolls. **End** switches the mod on and off.
- **[Smooth Stray Animations](https://github.com/edwvee-vibe/pathologic2-smooth-stray-animations)**: a few dozen rare
  staged characters and cutscene actors. Tested less than the others. **Insert** switches the mod on and off.
- **World Tuner**, *Update rates*: the sun and its shadows (5 times a second in the game), weather changes (5) and
  birds (30).

## Optimization and bug fixes

- **[Stutter Reduction](https://github.com/edwvee-vibe/pathologic2-stutter-reduction)**: reduces the short stutters
  while walking or running through the Town. Its settings are in `BepInEx\config\pathologic2.stutterreduction.cfg`
  and differ between the [two archives](#two-archives).
- **World Tuner** fixes two bugs of the game, both on by default: flat-white props in houses (wrong lighting, because
  the game never rebuilds the light probes of the house scenes it loads) and near rain missing over bare ground.
- **[Georgy Room Lighting](https://github.com/edwvee-vibe/pathologic2-georgy-room-lighting)**: replaces the broken
  lightmap of Georgy Kain's house in the Horns (big dark and light rectangles on the walls) with one re-baked for the
  room. Its mode is set in `BepInEx\config\pathologic2.georgyroomlighting.cfg`.

## Tune it to your taste

The rest of World Tuner's window (**F6**): weather (any of the game's weathers, a lock against the game's scripts, wet
or dry streets), sky (clouds, day and night light, sun, moon and stars, colours, the town's latitude, longitude and
date), render quality (ambient occlusion, shadows, anisotropic filtering), crowds, lamps, the player's lantern, birds
and falling leaves, post-processing filters, screen effects, time of day, physics rate, player movement speed, a free
camera (**F9**) and tools to compare settings (a hitch monitor and route recording, **F11** / **Shift+F11**). Most tabs have presets that can be saved and shared as text files.

The on / off keys switch a mod between its fix and the game's own behaviour, so you can compare. The versions of the
mods in an archive are listed at the end of the README inside it.

## Requirements

- **Pathologic 2** for Windows, version 2.1 (the current Steam version).
- **BepInEx 5, 64-bit (x64)**. It is not included in the archive. BepInEx 6 and the x86 build are not supported.
  The mods are tested with BepInEx 5.4.23.
- **For DLSS/DLAA:** an NVIDIA RTX graphics card and two NVIDIA libraries next to `Pathologic.exe`, which are not
  included either. Where to get them: see [Native libraries for DLSS](https://github.com/edwvee-vibe/pathologic2-dlss#native-libraries-for-dlss).
  Without them the DLSS mod keeps the game's TAA and still adds its sharpness setting; everything else works.

## Two archives

The archives have the same mods and differ only in the settings of Stutter Reduction:

- `Pathologic2NextZhorEdition-<version>.zip`: for a PC that runs the game steadily above about 80 FPS.
- `Pathologic2NextZhorEdition-<version>-WeakPC.zip`: for weaker PCs. Stutter Reduction does not pass through the Town's
  scenes in the main menu (about 2 GB less RAM and a shorter wait in the menu) and spreads loading over more frames
  when the frame rate is low.

## Installation

1. Install BepInEx 5 x64 if you don't have it yet:
   - Download `BepInEx_win_x64_5.4.x.x.zip` from the
     [BepInEx releases page](https://github.com/BepInEx/BepInEx/releases). Pick the latest 5.4 release, not 6.x.
   - Extract it into the game folder, next to `Pathologic.exe`. For Steam that is usually
     `C:\Program Files (x86)\Steam\steamapps\common\Pathologic\`.
   - Start the game once and quit.
2. Extract the archive into the game folder and agree to replace files. The mods end up in `BepInEx\plugins\` and
   `BepInEx\patchers\`. If you already use some of these mods, this replaces them with the versions from the pack;
   the settings of Stutter Reduction (`BepInEx\config\pathologic2.stutterreduction.cfg`) are replaced too, the settings
   of the other mods are kept.
3. Start the game. The main menu is busy for some seconds after it appears: Stutter Reduction loads parts of the Town
   in advance there.

## Game files the pack changes

Six of the mods change the game only in memory. Two of them write into game files at every start of the game, so
their fixes come back after a game update as well:

- **Hair Dither Fix**: `globalgamemanagers.assets` (two hair shaders).
- **Stutter Reduction**: `resources.assets` and `sharedassets*.assets` (how sounds are loaded), `level526` and
  `level527` (four colliders of the locomotive at the military base).

Steam's "Verify integrity of game files" puts the original files back.

## Turning a mod off, uninstalling

- Most mods are turned off by deleting their folder in `BepInEx\plugins\`.
- **Hair Dither Fix**: set `Enabled = false` in `BepInEx\config\pathologic2.hairdither.cfg` and start the game once
  (the original file is put back), then delete `BepInEx\patchers\pathologic2-fix-hair-dither`.
- **Stutter Reduction**: set `ShortSoundsInMemory = false`, `LongSoundsInMemory = false` and
  `ReplaceMirroredColliders = false` in `BepInEx\config\pathologic2.stutterreduction.cfg` and start the game once
  (the original bytes are written back), then delete both `pathologic2-stutter-reduction` folders (in
  `BepInEx\plugins` and `BepInEx\patchers`).
- **Everything at once**: delete the folders of the pack's mods in `BepInEx\plugins\` and `BepInEx\patchers\`, then run
  Steam's "Verify integrity of game files". To turn off BepInEx itself, delete `winhttp.dll` next to `Pathologic.exe`.

## Problems

Press a mod's on / off key to check whether the problem comes from it, and see the mod's own README. Please report bugs
in the repository of the mod they come from; `BepInEx\LogOutput.log` helps.

## Building

`build.ps1` makes the release archives. The mods and their pinned commits are listed in `pack.json`. For each mod the
script clones its repository into `work\`, checks out the pinned commit, runs the mod's own `build.ps1` and takes its
release archive; then it merges them into `dist\Pathologic2NextZhorEdition-<version>.zip` and `...-WeakPC.zip`.

```
powershell -NoProfile -ExecutionPolicy Bypass -File build.ps1               # pinned commits from GitHub
powershell -NoProfile -ExecutionPolicy Bypass -File build.ps1 -PinLatest    # first move every pin to the mod's current main
powershell -NoProfile -ExecutionPolicy Bypass -File build.ps1 -Local        # the neighbouring working folders as they are (test builds, "-local" archives)
```

The mods are built against the game and BepInEx in `-GameDir` (default: the Steam folder), so both must be installed.
Hair Dither Fix also needs the original `globalgamemanagers.assets` files, which are not in its repository: they are
taken from `..\pathologic2-fix-hair-dither\backup\`. Stutter Reduction makes its release configs from the config BepInEx
wrote for it in the game folder, so the mod must have been installed and the game started once.

## License

MIT for the pack's scripts. Every mod comes with its own license file (all MIT) in its folder.
