# Vector Pulse lib layout

This folder is split by responsibility, so new code has an obvious home.

- `core/` - app-wide infrastructure that is not tied to one screen.
  - `assets/` - runtime asset caches and loaders.
  - `services/` - persistence, audio, ads, platform bridges.
- `domain/` - pure game/domain models used across the app.
  - `models/` - entities, value objects, upgrade definitions, maps.
- `game/` - gameplay rules and simulation.
  - `engine/` - main game state and frame update orchestration.
  - `systems/` - spawning, combat systems, upgrades, talents, loadouts.
- `data/` - static gameplay data and registries.
  - `synergies/` - weapon synergy definitions and registry.
- `features/` - user-facing screens grouped by feature.
  - `main_menu/` - start screen and store entry.
  - `gameplay/` - active run screen.
  - `base/` - base, character, weapon, and talent screens.
- `presentation/` - shared UI and rendering code.
  - `dialogs/` - reusable game dialogs.
  - `overlays/` - HUD, boss intro, pause/death/level overlays.
  - `rendering/` - custom painters, character painters, weapon painters.

Current goal: files are moved into SOLID-friendly boundaries without changing behavior.
Next good step: split `game/engine/game_engine.dart` into smaller orchestration services.
