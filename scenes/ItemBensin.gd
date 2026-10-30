extends Area2D

@export var jumlah_tambahan: float = 30.0 # Jumlah bensin yang didapat

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _on_body_entered(body):
	# Pastikan yang menabrak adalah Player yang memiliki fungsi isi_bensin
	if body.has_method("isi_bensin"):
		body.isi_bensin(jumlah_tambahan)
		queue_free() # Hancurkan/hilangkan bensin dari jalan setelah diambil
