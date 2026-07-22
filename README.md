# CJS Wakeful Trait Fix

Restores Project Zomboid's vanilla **Wakeful** trait (`base:needslesssleep`) to the positive-trait list when the game's own character-creation rules allow it.

The B42 versions of Simple Overhaul: Traits and Occupations mark sleep traits as disabled in multiplayer. More Description for Traits mistakenly applies that flag in single-player too, hiding Wakeful. This mod leaves the existing vanilla/SOTO trait definition intact and appends it only when another trait-list implementation omitted it.

The fix:

- preserves the current trait cost and description;
- preserves More Description for Traits' enhanced tooltip when that mod is active;
- respects vanilla multiplayer sleep settings;
- respects selected-trait exclusions and avoids duplicate entries;
- has no hard dependency and is harmless when Wakeful is already listed.

Load this mod after other character-creation or trait-list mods.

## Layout

- `42/` contains the B42.19 client patch and metadata.
- `common/` is the required lowercase shared-version folder for native Linux B42.19 discovery.

## Validation

From the repository root:

```bash
lua5.1 tests/test_wakeful_trait_fix.lua
lua5.1 -e "assert(loadfile('42/media/lua/client/CJSWakefulTraitFix.lua'))"
```
