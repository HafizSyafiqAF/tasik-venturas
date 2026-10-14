extends Node

signal fuel_changed(current_fuel: float)
signal fuel_empty

var max_fuel: float = 100.0
var current_fuel: float = 100.0
var depletion_rate: float = 2.0 # 2% per detik saat ngegas

func reset_fuel():
	current_fuel = max_fuel
	fuel_changed.emit(current_fuel)

func consume_fuel(delta: float):
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return
		
	current_fuel -= depletion_rate * delta
	current_fuel = clamp(current_fuel, 0.0, max_fuel)
	fuel_changed.emit(current_fuel)
	
	if current_fuel <= 0.0:
		fuel_empty.emit()

func add_fuel(amount: float = 30.0):
	current_fuel = clamp(current_fuel + amount, 0.0, max_fuel)
	fuel_changed.emit(current_fuel)
