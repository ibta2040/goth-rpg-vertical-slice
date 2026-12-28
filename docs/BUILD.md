# Build instructions

## Prerequisites
- Godot 4.8 (or matching) installed.
- Export templates installed (Godot → Editor → Manage Export Templates → Download, or extract the official `Godot_v4.8-stable_export_templates.tpz` into `~/.local/share/godot/export_templates/4.8.stable/`).

## Fetch assets (optional)
The game falls back to primitive meshes if models are missing.
To use the CC0 models, run:
```
bash scripts/download_assets.sh
```

## Run from source
```
godot --headless scenes/game.tscn
godot --headless tests/test_runner.tscn
```

## Export
Linux:
```
godot --headless --export-release "Linux/X11" build/linux/game.x86_64
```
Windows:
```
godot --headless --export-release "Windows Desktop" build/windows/game.exe
```

Exported binaries go in `build/` (gitignored). Do not commit them.

## Notes
- `export_presets.cfg` is committed.
- Keep the repo under ~100 MB: large binaries (export templates, builds) are not committed.
