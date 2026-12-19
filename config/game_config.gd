class_name GameConfig
extends Resource

@export_range(1, 5) var total_days: int = 3
@export_range(0, 1, 0.01) var good_probability: float = 0.8
@export_range(0, 1, 0.01) var bad_probability: float = 0.2
@export_range(0, 1, 0.01) var success_fraction_to_exceed: float = 0.5
@export var replace_miracles: bool = true
@export var debug_enabled: bool = false


func is_valid() -> bool:
	return (
		total_days in range(1, 6)
		and 0 <= bad_probability
		and bad_probability < good_probability
		and good_probability <= 1
		and 0 <= success_fraction_to_exceed
		and success_fraction_to_exceed < 1
	)
