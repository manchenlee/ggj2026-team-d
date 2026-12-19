AGENTS.md
1. Project Overview
- This is a Godot game developed for Girls Game Jam 2026, Team D.
- Theme: Black Swan.
- The game is storytelling-driven, randomized, and art-heavy.
- Gameplay requirements may change rapidly during the jam.
- Prioritize a playable, maintainable game over architectural perfection.
- Desktop development resolution: 1920 × 1080, windowed.
- Primary release target: Web (HTML5).
- Confirm and pin the Godot version before introducing version-specific APIs.
2. Development Principles
- Keep gameplay logic, narrative data, game state, and presentation separate.
- Use object-oriented design with focused responsibilities. Prefer composition, signals, and small reusable scenes over deep inheritance.
- Use typed GDScript where practical and follow gdlint conventions.
- Avoid unnecessary abstractions, dependencies, global state, and speculative features.
- Keep changes small, reversible, and compatible with ongoing work by other contributors.
- Do not invent game rules, story branches, or art direction without approval.
3. Project Structure
Create directories only when needed. Suggested layout:
res://
  core/          # Shared game state, events, randomization
  features/      # Independent gameplay modules
  narrative/     # Story loading and progression
  scenes/        # Top-level game scenes
  ui/            # Reusable UI components
  assets/        # Art, animation, fonts, audio
  data/          # Generated narrative data
  config/        # Gameplay configuration and log messages
  addons/        # Approved Godot plugins
  tests/         # Behavior and data validation tests
  tools/         # Development utilities
.github/workflows/ # CI
Keep feature-specific scenes, scripts, and resources together where appropriate. Avoid circular dependencies and unnecessary autoloads.
4. Coding Standards
- Use snake_case consistently for script files, asset files, scene files, resource files, directories, component names, variables, functions, signals, and configuration keys (e.g., story_manager.gd, character_portrait.png, dialogue_box.tscn, event_weight).
- Preserve standard GDScript exceptions: PascalCase for declared class names and UPPER_SNAKE_CASE for constants. Do not rename Godot built-in APIs or third-party identifiers.
- Use gdlint and gdformat from a pinned gdtoolkit version.
- Prefer descriptive names, small functions, explicit types, and clear interfaces.
- Use comments to explain non-obvious decisions, not restate code.
- Avoid fragile absolute node paths, implicit scene-tree dependencies, and duplicated logic.
- Use signals or explicit interfaces to communicate between independent modules.
- Do not suppress lint rules merely to pass CI.
5. Configuration and Logging
- Externalize gameplay tuning parameters, probabilities, thresholds, durations, narrative text, and user-facing strings.
- Prefer typed Godot Resources (.tres) for editable gameplay configuration; use CSV or JSON where appropriate for imported data.
- Store reusable log message templates in a dedicated configuration or message catalog. Keep log IDs stable and include useful runtime context.
- Do not externalize every local variable or implementation constant.
- Define defaults and validate configuration at load time. Report invalid values clearly.
- Avoid duplicating the same parameter across multiple files.
- Keep debug logging configurable and disable verbose output in release builds.
6. Narrative and Localization
Source of truth:
https://docs.google.com/spreadsheets/d/1aBYPqxKUKs0q1oFaLDVhRhbtwn5MSdrZr2QSAjKOEGI/edit?gid=0#gid=0

Synchronization plugin:
https://github.com/SybrenVP/LocalizationSync
- Use LocalizationSync to synchronize supported localization data from Google Sheets.
- Verify the plugin's supported formats and the actual sheet schema before implementing the importer. If branching metadata is not supported, use a separate minimal importer for that metadata.
- Keep narrative text separate from gameplay logic. Reference story content using stable IDs, not row numbers or literal dialogue strings.
- Do not edit the source spreadsheet, its schema, or generated files manually without approval.
- Commit a validated local snapshot so the game and CI can run without Google Sheets access.
- Do not require network access or spreadsheet credentials during gameplay.
- Validate duplicate IDs, missing translations or required text, invalid branch targets, and missing referenced assets as applicable to the agreed schema.
- Preserve the last valid snapshot when synchronization or validation fails.
- Keep credentials outside the repository and exported game.
7. Gameplay and Randomization
- Isolate gameplay rules from scene rendering, animation, and UI.
- Keep probabilities, weights, eligibility conditions, and balancing parameters configurable.
- Use a controlled RandomNumberGenerator for gameplay decisions and support an explicit seed for reproduction.
- Keep cosmetic randomness separate from gameplay randomness where reproducibility matters.
- Handle empty candidate pools, invalid weights, and unavailable story branches explicitly.
- Keep the game state authoritative; UI and animation should reflect it rather than independently modifying rules.
- Do not assume a particular gameplay loop until the team defines it.
8. Art, UI, and Audio
- Allow placeholder assets to be replaced without changing gameplay code.
- Use exported resource references, reusable scenes, and stable asset IDs where useful.
- Preserve original artwork. Do not overwrite, resize, compress, or delete artist-owned source files without approval.
- Keep large editable source files separate from runtime assets where practical.
- Use snake_case for asset names and organize assets by type or feature.
- Use Control nodes, anchors, and containers for UI layout.
- Preserve the 1920 × 1080 design aspect ratio when resizing; verify browser canvas scaling and letterboxing.
- Check text wrapping, CJK font coverage, missing glyphs, and readability.
- Separate music, sound effects, and voice into appropriate audio buses when used.
- Avoid excessive texture memory, unnecessary large transparent images, and unused assets in release exports.
- Record asset licenses and credits.
9. Web Deployment
- Treat Web compatibility as a development constraint from the beginning.
- Prefer the Compatibility renderer for Godot 4 Web exports unless the pinned version and tested requirements justify otherwise.
- Avoid native-only dependencies, OS-specific APIs, and unsupported rendering features.
- Use user:// for runtime persistence if required; do not assume unrestricted filesystem access.
- Account for browser audio autoplay restrictions and hosting requirements for threaded exports.
- Keep export presets reproducible and exclude credentials, source art, and unnecessary development files.
- Test the actual exported game through an HTTP server in target browsers, not only inside the editor.
10. Behavior Testing and CI
- Test observable behavior and stable invariants rather than fragile implementation details.
- Update tests when approved gameplay requirements change; do not weaken tests merely to make them pass.
- Prioritize tests for story progression, valid transitions, random selection, configuration loading, and game-state reset.
- Use fixed seeds for deterministic tests and validate edge cases.
- Choose a lightweight test runner compatible with the pinned Godot version; avoid adding multiple test frameworks.
- CI should run on pull requests and include:
  1. gdlint and gdformat --check.
  2. Headless Godot project import and load checks.
  3. Configuration and narrative data validation.
  4. Automated behavior tests.
  5. Web export smoke checks once the export pipeline is configured.
- CI must not depend on live spreadsheet access for ordinary tests.
- Use manual browser and visual checks for behavior that cannot be reliably tested headlessly.
11. Debugging
- Add development-only tools when useful: seed display, story jump, state inspection, and restart.
- Keep debug controls disabled or excluded in release builds.
- Report errors with actionable context, including story IDs, configuration keys, or seeds where relevant.
- Do not silently swallow errors or substitute invented narrative content.
12. Git and Collaboration
- Inspect the working tree before making changes. Preserve existing uncommitted work.
- Keep commits and diffs focused on the requested task.
- Do not commit .godot/ caches, local credentials, or generated build outputs unless explicitly required.
- Preserve Godot resource UID files and required import metadata under version control as appropriate for the pinned version.
- Coordinate changes to shared scenes, project.godot, export presets, and asset paths.
- Do not perform destructive Git operations, force pushes, mass renames, or unrelated refactoring without approval.
13. Agent Workflow
Before implementation:
- Read this file and relevant existing code, scenes, and data contracts.
- Identify the smallest implementation that meets the requested behavior.
- Ask for clarification when an unresolved design decision would materially affect gameplay or shared interfaces.
During implementation:
- Preserve existing behavior outside the requested scope.
- Prefer extending existing components over creating competing implementations.
- Do not add dependencies, change the Godot version, or modify external services without approval.
- Update relevant tests and documentation alongside behavior changes.
After implementation:
- Run applicable lint, import, validation, and behavior checks.
- Report changed files, implemented behavior, assumptions, test results, and remaining risks.
- Clearly distinguish verified behavior from untested behavior.
- Do not claim a test or build passed unless it was actually run successfully.
14. Definition of Done
A feature is complete when:
- The requested behavior is implemented and can be demonstrated.
- Relevant lint and automated checks pass, or blockers are explicitly documented.
- Gameplay parameters and narrative content are editable without unnecessary code changes.
- Existing features and contributor assets are preserved.
- Web compatibility has been checked when affected, or remaining verification is documented.
15. Pending Team Decisions
- Exact Godot version and export template version.
- Core gameplay loop and narrative branching schema.
- Supported languages and font requirements.
- Test framework and CI environment.
- Web hosting platform and export size/performance budgets.
- Asset naming, ownership, and delivery conventions.
Do not treat pending decisions as approved requirements. Use reversible defaults only when necessary and disclose them.