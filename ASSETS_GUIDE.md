# Asset Pack — Legend of Immortal Realms

This pack adds visual assets and concept references to the Flutter/Flame project.

## Included
- `images/characters/cultivator_sprite_sheet.png`: generated character action sheet.
- `images/characters/cultivator_sprite_reference.png`: duplicate reference copy.
- `images/monsters/monster_boss_concept_panel.png`: monster/boss concept panel.
- `images/maps/environment_concept_panel.png`: environment and map concept panel.
- `images/effects/*concept_panel.png`: skill/VFX concept panels.
- `images/items/item_equipment_concept_panel.png`: item/equipment concept panel.
- `images/ui/game_ui_concept_panel.png`: UI concept panel.
- `images/reference/asset_showcase_reference.png`: full art direction reference.
- `audio/sfx/*.wav`: simple placeholder sound effects already included.

## Important
The character sheet and concept panels are visual assets/reference sheets, not yet individual transparent,
frame-aligned animation atlases. The generated character sheet has a checkerboard-style backdrop.
The concept panels contain multiple objects and labels. They should not be sliced and animated as if
they were production-ready sprites without cleanup and frame-by-frame validation.

The current game code is still a playable prototype and does not yet load these new image panels as
in-game animated sprites, maps, or interface skins. Audio files are included but playback integration
is not yet connected. This pack does not claim to be a finished commercial art pipeline.

All image assets are declared under `assets/images/` in `pubspec.yaml`.
