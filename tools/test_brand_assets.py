"""Brand assets of the app are the derived D-046 Todelora leaves assets (AL1-SPEC-0028 V01/V05; was D-027 bird).

The app icon (.icns copied into the bundle by scripts/build-app.sh, the Dock icon), the in-app symbol and the README
logos must be byte-identical to the output of design/brand/derive_todelora_assets.py run on heygenda-strategy
04-design/brand/source/todelora-leaves-light-approved.png (sha256 8acc221c…; hashes in design/brand/MANIFEST.json).
Never redraw, recolor or substitute them, and never use the glow master (marketing only): re-derive, copy, then
update the hashes here. Standard library only (runs in the ui-gate job and on Windows).
"""

from __future__ import annotations

import hashlib
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# Path in this repository -> derived asset (design/brand/MANIFEST.json) and its sha256.
PINNED = {
    "App/AppIcon.icns": ("macos/AppIcon.icns", "25016dd9edcf3f72eb43aba3cb4c53a85cf65b1a70dcfeab22e71d9df7f7d7a3"),
    "HeyGendaKit/Sources/HeyGendaUI/Resources/Images/todelora_symbol.png": ("symbol/todelora-symbol-512.png", "bf36ecac965848a166a74ce843af15cc6efec659067ac599dce82f1e5fce5483"),
    "docs/images/todelora-symbol-64.png": ("symbol/todelora-symbol-64.png", "90b78529523f68f84ada7a24ec44e6faaa52601ca76e7213b593ac4ab8ef7c10"),
    "docs/images/todelora-symbol-512.png": ("symbol/todelora-symbol-512.png", "bf36ecac965848a166a74ce843af15cc6efec659067ac599dce82f1e5fce5483"),
    "docs/images/todelora-symbol-1024.png": ("symbol/todelora-symbol-1024.png", "935b328e7be2e57289c5e3dcaa92473a191f9a77bacda89d8628c19bc2edcec3"),
}


class BrandAssetsTest(unittest.TestCase):
    def test_assets_are_the_derived_d046_assets(self) -> None:
        for rel, (source, digest) in PINNED.items():
            with self.subTest(rel):
                path = ROOT / rel
                self.assertTrue(path.is_file(), f"{rel} is missing")
                self.assertEqual(hashlib.sha256(path.read_bytes()).hexdigest(), digest, f"{rel} is not derived {source}")

    def test_pins_match_the_derivation_manifest(self) -> None:
        manifest = json.loads((ROOT / "design/brand/MANIFEST.json").read_text(encoding="utf-8"))
        self.assertEqual(manifest["master"]["sha256"], "8acc221cb5927383b4a660302f1b17ea10fc68574ba60819c3eed0c45b2f6888")
        for rel, (source, digest) in PINNED.items():
            with self.subTest(rel):
                self.assertEqual(manifest["files"].get(source), digest)

    def test_no_other_logo_or_banner_images(self) -> None:
        # Outdated artwork (the retired bird and pre-D-027 banner) must not come back next to the pinned assets.
        images = {p.relative_to(ROOT).as_posix() for p in (ROOT / "docs/images").glob("*.png")}
        self.assertEqual(images, {r for r in PINNED if r.startswith("docs/images/")})


if __name__ == "__main__":
    unittest.main()
