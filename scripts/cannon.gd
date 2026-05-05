extends Node2D

@export var shootRight: bool = true
@export var projectileSpeed: float = 200.0

const ProjectileScene: PackedScene = preload("res://scenes/pirate/cannon_projectile.tscn")


func fireCannon() -> void:
	$Fire.play()
	$CannonBody/CPUParticles2D.emitting = true
	$CannonBody/CannonSprite.animation = 'fire'
	$CannonBody/CannonSprite.connect("animation_looped", func():
		$CannonBody/CannonSprite.animation = 'idle'
	)

	var projectile: CharacterBody2D = ProjectileScene.instantiate()
	projectile.global_position = $ProjectileSpawnMarker.global_position
	get_parent().add_child(projectile)
	projectile.setup(shootRight, projectileSpeed)


func _on_fire_timer_timeout() -> void:
	fireCannon()
