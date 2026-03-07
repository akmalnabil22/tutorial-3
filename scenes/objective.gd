extends Node2D
@export var animated_sprite_2d: AnimatedSprite2D
@export var win_audio: AudioStreamPlayer2D
@export var audio_unlock: AudioStreamPlayer2D
@export var collision_shape_2d: CollisionShape2D

var unlocked = false

func _on_Key_Trigger(body):
	if body.name == "Player":
		audio_unlock.play()
		animated_sprite_2d.play("flag")
		unlocked = true
		collision_shape_2d.queue_free()

func _on_Flag_Trigger(body):
	if body.name == "Player" and unlocked:
		win_audio.play()
