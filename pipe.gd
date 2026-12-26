extends Area2D

signal hit
signal scored

func _ready():
	for area in [self] + find_children("*", "Area2D"):
		if area == $ScoreArea:
			continue
		area.monitoring = true
		area.collision_mask = 0xFFFFFFFF # detect every layer
		if not area.body_entered.is_connected(_on_body_entered):
			area.body_entered.connect(_on_body_entered)
		print(area.name, " shapes: ", area.get_shape_owners().size())
	if not $ScoreArea.body_entered.is_connected(_on_score_area_body_entered):
		$ScoreArea.body_entered.connect(_on_score_area_body_entered)

func _on_body_entered(body):
	if body.name == "Bird":
		print("PIPE HIT")
		hit.emit()

func _on_score_area_body_entered(body):
	if body.name == "Bird":
		scored.emit()
