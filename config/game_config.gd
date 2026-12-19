class_name GameConfig
extends Resource

@export_range(1, 5) var total_days: int = 3
@export_range(0, 100) var initial_baseline: int = 50
@export_range(1, 100) var hover_offset: int = 10
@export_range(1, 100) var offering_probability_offset: int = 20
@export_range(1, 100) var permanent_baseline_delta: int = 10
@export_range(0, 1, 0.01) var positive_ratio_threshold: float = 0.5
@export var replace_miracles: bool = true
@export var debug_enabled: bool = false


func is_valid() -> bool:
	return (
		total_days in range(1, 6)
		and initial_baseline in range(101)
		and hover_offset in range(1, 101)
		and offering_probability_offset in range(1, 101)
		and permanent_baseline_delta in range(1, 101)
		and 0 <= positive_ratio_threshold
		and positive_ratio_threshold < 1
	)
