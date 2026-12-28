#!/usr/bin/env bash
# Downloads CC0 (CC0-1.0) GLB models from Flockbay (Kenney packs).
# Run from the project root: bash scripts/download_assets.sh
set -e
mkdir -p assets/models
cd assets/models
python3 - <<'PY'
import urllib.request
files = {
    "character-human.glb": "https://api.flockbay.com/bootstrap/library/models/v1/19bb0f273a3da366517e4bfdaf0dac96faef21d2419b948c4456ae47ac4e0ec7/character-human.glb",
    "character-orc.glb": "https://api.flockbay.com/bootstrap/library/models/v1/3d6a63f26e3549386fced88d57c59c592cba6b24c21673b90ec7bec3a1ff82ea/character-orc.glb",
    "gate.glb": "https://api.flockbay.com/bootstrap/library/models/v1/5cde949a990e5dbed7b32e89f1111ce5e8d8e144e9e8174011dfc1a933187b32/gate.glb",
    "low-detail-building-h.glb": "https://api.flockbay.com/bootstrap/library/models/v1/f3fad047dc20e9d1866fae494145ae60ccbb1f9b39bec4712aa4e3eb8a457802/low-detail-building-h.glb",
    "low-detail-building-b.glb": "https://api.flockbay.com/bootstrap/library/models/v1/ac90615f7e680a4565f736262ac459530a86480577443f426d1d14ff0e8a95ae/low-detail-building-b.glb",
}
for name, url in files.items():
    print("Downloading", name)
    urllib.request.urlretrieve(url, name)
print("Done. Models are CC0-1.0 (Kenney via Flockbay).")
PY
