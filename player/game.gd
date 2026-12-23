extends Node3D

var player_score = 0
@onready var label = %Label

func increase_score():
	player_score += 1
	label.text = "Score: " + str(player_score)
	
func do_puff(mob_global_position):
	const SMOKE_PUFF = preload("uid://cjk3frr43yesb")
	var poff = SMOKE_PUFF.instantiate()
	add_child(poff)
	poff.global_position = mob_global_position
	%puff_sound.play()
	
func _on_mob_spawner_3d_mob_spawned(mob):
	mob.died.connect(func on_mob_died():
		increase_score()
		do_puff(mob.global_position)
		)
	do_puff(mob.global_position)

func _on_kill_plane_body_entered(body):
	get_tree().reload_current_scene.call_deferred()
