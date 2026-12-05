#!/usr/bin/env python3
"""Quick safety guard for v2.2.1 visual scripts. NOT a Godot parser."""
from pathlib import Path
r=Path(__file__).resolve().parents[1]
shield=(r/'scripts/shield_pickup.gd').read_text(encoding='utf-8')
assert 'var sp: Vector2 = at + offset' in shield
for name in ['shield_pickup.gd','star.gd','room.gd','relic.gd']:
    text=(r/'scripts'/name).read_text(encoding='utf-8')
    assert ' + PackedVector2Array(' not in text, f"Potential packed-array + in {name}"
    assert 'var outline: PackedVector2Array' in text, f"Explicit polygon outline missing: {name}"
assert 'var sparkle_angles: Array[float]' in (r/'scripts/star.gd').read_text(encoding='utf-8')
print('Known Godot parser regression patterns: OK (static only)')
