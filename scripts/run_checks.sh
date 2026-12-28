#!/usr/bin/env bash
set -e
echo "== Open project =="
godot --headless --quit
echo "== Load game scene =="
godot --headless scenes/game.tscn
echo "== Run tests =="
godot --headless tests/test_runner.tscn
echo "== Done =="
