extends Node
## Cross-system signals only. No logic here.

# Game flow
@warning_ignore("unused_signal")
signal game_state_changed(new_state: Enums.GameState)
@warning_ignore("unused_signal")
signal start_wave_requested
@warning_ignore("unused_signal")
signal wave_changed(current: int, total: int)
@warning_ignore("unused_signal")
signal wave_cleared(current: int, total: int)

# Enemies
@warning_ignore("unused_signal")
signal enemy_spawned(enemy: Node)
@warning_ignore("unused_signal")
signal enemy_killed(enemy: Node, reward: int)
@warning_ignore("unused_signal")
signal enemy_reached_base(enemy: Node, damage: int)

# Units
@warning_ignore("unused_signal")
signal unit_card_selected(data: UnitData)
@warning_ignore("unused_signal")
signal unit_card_deselected
@warning_ignore("unused_signal")
signal unit_placed(unit: Node)
@warning_ignore("unused_signal")
signal unit_sold(unit: Node)
@warning_ignore("unused_signal")
signal unit_merged(unit: Node)
@warning_ignore("unused_signal")
signal unit_destroyed(unit: Node)
@warning_ignore("unused_signal")
signal unit_fired(unit: Node)

# Economy / base
@warning_ignore("unused_signal")
signal gold_changed(new_amount: int)
@warning_ignore("unused_signal")
signal base_hp_changed(new_hp: int)
@warning_ignore("unused_signal")
signal base_damaged(damage: int, current_hp: int)
@warning_ignore("unused_signal")
signal base_destroyed
