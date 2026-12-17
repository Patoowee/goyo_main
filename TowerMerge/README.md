# Tower Merge Defense (Godot 4.3+)

Open with Godot 4.3 or newer (Project Manager -> Import -> select project.godot), then press F5.
The first open imports assets and registers the class_name scripts; if you ever see
"class not found" errors, use Project -> Reload Current Project.

## Controls
- Click a card in the bottom panel, then click a free cell to build.
  - Blue cells beside the road: Towers. Orange cells on the road: Walls (blockers with HP).
- Right-click / Esc: cancel the selected card.
- Right-click a unit (no card selected): sell for 50% of its cost.
- Drag a unit onto another unit of the same type: merge into the next level (free).
- "Start Wave" begins the next wave. Survive all 3 waves to win.

## Tuning
Everything numeric lives in data/*.tres (units, enemies, waves). Base HP is on base.tscn.
