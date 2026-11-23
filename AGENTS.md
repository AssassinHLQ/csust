<!-- BEGIN:godot-mcp -->
## Godot (managed by godot-mcp; edit outside these markers)

- This is a Godot 4.7 project. Your training data may be older: use Godot 4 APIs and GDScript 2.0 syntax, never Godot 3.
- Use the `godot_*` MCP tools. Start with `godot_status`, then `godot_project_info` for the main scene, autoloads and input actions.
- Change scenes with the scene/node tools, not by hand-editing `.tscn` text. If the editor is open, edits there are undoable; save with `godot_scene_save`.
- Don't edit `.godot/` (generated cache). Keep `*.uid` and `*.import` files next to their resources when moving files.
- Check your work: `godot_run_start` (mode "process"), then `godot_run_output` with level "error".
- C# project: build before running (`godot --headless --build-solutions --quit`).
<!-- END:godot-mcp -->

## Workspace authoring and validation rules

- Persist fixed scene content as editor-editable nodes/resources. Use the Godot MCP editor scene/node tools to author and save it; do not build fixed scene content in the game runtime.
- Prefer headless validation. Do not start a game process or open/focus a window just to inspect visuals. Follow the parent GODOT `AGENTS.md` rules for offscreen probes and foreground protection.
