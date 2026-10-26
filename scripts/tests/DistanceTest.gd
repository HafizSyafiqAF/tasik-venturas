
extends Node2D

func _ready():
    print("=== PENGUJIAN DISTANCE TRACKING ===")

    GameManager.start_game()

    # TC-08: Pemain lebih cepat
    DistanceManager.reset_distance()
    DistanceManager.update_distance(60.0, 1.0)
    print("TC-08: ", DistanceManager.begal_distance)

    # TC-10: Kecepatan sama
    DistanceManager.reset_distance()
    DistanceManager.update_distance(40.0, 1.0)
    print("TC-10: ", DistanceManager.begal_distance)

    # TC-09: Begal lebih cepat
    DistanceManager.reset_distance()
    DistanceManager.update_distance(20.0, 1.0)
    print("TC-09: ", DistanceManager.begal_distance)

    print("=== PENGUJIAN SELESAI ===")
