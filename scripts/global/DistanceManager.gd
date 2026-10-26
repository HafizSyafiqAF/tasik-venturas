
extends Node

signal distance_changed(distance: float)

# Konfigurasi jarak begal
var initial_distance: float = -60.0
var begal_distance: float = -60.0
var begal_speed: float = 40.0
var max_distance: float = -100.0

func reset_distance():
    begal_distance = initial_distance
    distance_changed.emit(begal_distance)

func update_distance(player_speed_kmh: float, delta: float):

    # Hanya berjalan saat permainan aktif
    if GameManager.current_state != GameManager.GameState.PLAYING:
        return

    # Selisih kecepatan dalam meter/detik
    var speed_diff: float = (begal_speed - player_speed_kmh) / 3.6

    # Memperbarui jarak relatif begal
    begal_distance += speed_diff * delta

    # Membatasi jarak begal
    begal_distance = clampf(
        begal_distance,
        max_distance,
        0.0
    )

    # Mengirim perubahan jarak
    distance_changed.emit(begal_distance)

    # Mengecek apakah begal berhasil menyusul
    if begal_distance >= 0.0:
        GameManager.game_over("Tertangkap Begal")