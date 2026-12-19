# Changelog

## 0.4.4 — 2026-12-19

- Restored target arrow visibility with BlizzThreatPlates-Forever 2.0.0 by recognising the new Coherent nameplate renderer.
- Adapted quest and elite indicator detection to the replacement health bar.
- Added a spacing fallback so optional indicator checks do not hide the arrows.
- Improved `/tbf debug` with renderer information.
- Retained native Blizzard and legacy BlizzThreatPlates compatibility and existing saved settings.

## 0.4.3

- Improved simultaneous quest and elite indicator clearance using addon-owned layout information.
- Preserved user-configured quest spacing for ordinary quest mobs.

## 0.4.2

- Reduced elite indicator clearance for a more compact appearance.

## 0.4.1

- Removed restricted frame coordinate measurements that could cause Lua errors and prevent arrows from displaying.
- Used nameplate indicator visibility and known layout offsets instead.

## 0.4.0

- Introduced automatic elite and rare elite indicator avoidance.
- Added level indicator avoidance for Blizzard's default nameplates.

## 0.3.0

- Introduced automatic quest icon detection and separate quest spacing.
- Added normal and quest target previews.

## 0.2.0

- Added the `/tbf` configuration panel, customisable arrow dimensions, spacing, colours and opacity.
- Added saved preferences and reset to defaults.
- Set the WoW Forever interface version to 16001.

## 0.1.0

- Initial prototype with static inward-facing arrows for attackable targets and diagnostic output.
