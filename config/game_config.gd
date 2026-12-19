class_name GameConfig
extends Resource

@export_range(1, 50) var offering_shift: int = 10
@export_range(1, 5) var total_days: int = 3
@export_range(0, 1, 0.01) var good_offering_positive_probability: float = 0.8
@export_range(0, 1, 0.01) var bad_offering_positive_probability: float = 0.2
@export_range(0, 1, 0.01) var positive_ratio_threshold: float = 0.5
@export var replace_miracles: bool = true
@export var debug_enabled: bool = false


func is_valid() -> bool:
	return (
		total_days in range(1, 6)
		and offering_shift in range(1, 51)
		and 0 <= bad_offering_positive_probability
		and bad_offering_positive_probability < good_offering_positive_probability
		and good_offering_positive_probability <= 1
		and 0 <= positive_ratio_threshold
		and positive_ratio_threshold < 1
	)
