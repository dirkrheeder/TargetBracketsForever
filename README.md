# Target Brackets Forever

<img src="assets/logo.png" alt="Target Brackets Forever logo" width="180">

**Know exactly which enemy you're targeting, even in the middle of a crowded dungeon pack.**

Target Brackets Forever is a lightweight, standalone addon for World of Warcraft: Forever. It highlights your current attackable target with two customisable inward-pointing arrows around its nameplate, without replacing your existing nameplate addon.

Originally created for dungeon tanking, it is equally useful for DPS players who want to identify their selected enemy quickly in crowded combat.

[Download on CurseForge](https://www.curseforge.com/wow/addons/target-brackets-forever) · [Screenshots and configuration gallery](https://www.curseforge.com/wow/addons/target-brackets-forever/gallery) · [Report an issue](https://github.com/dirkrheeder/TargetBracketsForever/issues)

## Features

- Clear, static arrows that follow your current target.
- Automatic spacing to avoid quest indicators and elite or rare elite dragon icons, including combined indicators.
- Automatic clearance for level indicators on standard Blizzard nameplates.
- Independent left and right spacing, adjustable quest spacing, arrow dimensions, colour and opacity.
- An in-game configuration window with a live preview and reset-to-defaults option.
- Settings saved between gaming sessions.
- Supports attackable NPCs and enemy players; friendly targets are excluded by design.
- Event-driven operation with no continuous polling and no external addon dependencies.

## Compatibility

| Client or nameplate renderer | Support |
| --- | --- |
| WoW Forever 1.60.1 (Interface 16001) | Supported |
| Standard Blizzard nameplates | Supported |
| BlizzThreatPlates-Forever 1.x | Supported |
| BlizzThreatPlates-Forever 2.0.0 (Coherent renderer) | Supported from v0.4.4 |
| Other nameplate addons or WoW client flavours | Not specifically tested |

The addon respects visible indicators where possible; custom layouts may require spacing adjustments. The game must be displaying a nameplate for the selected attackable unit.

## Installation

### CurseForge (recommended)

Install [Target Brackets Forever](https://www.curseforge.com/wow/addons/target-brackets-forever) using the CurseForge app, or download the addon ZIP and extract it into the WoW Forever `Interface/AddOns` directory.

For a manual installation, ensure the folder structure is exactly:

```text
Interface/AddOns/
└── TargetBracketsForever/
    ├── Arrow.tga
    ├── TargetBracketsForever.lua
    └── TargetBracketsForever.toc
```

Enable the addon in the in-game AddOns list. Fully restart the game if this is a new installation; use `/reload` after subsequent updates.

## Configuration

| Command | Purpose |
| --- | --- |
| `/tbf` | Open or close the configuration window. |
| `/tbf debug` | Display diagnostic information, including the detected renderer, quest indicator visibility and effective spacing. |

Settings apply immediately and are saved automatically.

| Setting | Description |
| --- | --- |
| Arrow width / height | Change the size of the arrows. |
| Normal left spacing | Base clearance on the left of a target's nameplate. |
| Right spacing | Base clearance on the right. |
| Quest left spacing | Minimum clearance when a quest indicator is present. |
| Opacity / colour | Adjust the appearance of the arrows. |

Elite marker clearance is applied automatically. The preview lets you compare normal and quest targets.

## Troubleshooting

If the arrows are missing:

1. Check that the addon is enabled and that enemy nameplates are visible.
2. Target an attackable enemy.
3. Open `/tbf` to check the arrow preview.
4. Run `/tbf debug` with that enemy selected.
5. If necessary, enable Lua errors with `/console scriptErrors 1` and run `/reload`.

When [reporting an issue](https://github.com/dirkrheeder/TargetBracketsForever/issues), include the addon version, WoW client build, nameplate addon version (if applicable), debug output and any Lua error or relevant screenshot. Please remove personal information from screenshots or logs.

## Development

The three addon runtime files live at the root of this repository. Documentation, artwork and tests are not required by the game.

Run the simulated nameplate smoke tests from the repository root:

```sh
lua tests/smoke.lua
```

The tests mock WoW UI objects to cover standard nameplates, legacy BlizzThreatPlates, the Coherent renderer, combined quest/elite spacing and fallback behaviour. They do not replace in-game testing.

To create a manual release archive from a committed revision, run:

```sh
git archive --format=zip --prefix=TargetBracketsForever/ \
  -o ../TargetBracketsForever-0.4.4.zip HEAD \
  TargetBracketsForever.toc TargetBracketsForever.lua Arrow.tga
```

Update the version in the TOC, changelog and archive filename for future releases. Submit changes through a pull request rather than pushing directly to `main`.

See [CHANGELOG.md](CHANGELOG.md) for release history.

## Licence

Released under the [MIT License](LICENSE).

**Less visual clutter. Clearer targeting. More focus on combat.**
