class_name BaseState
extends Node

enum State {
	Null,
	Idle,
	Chase,
	Attack_1
}

export (String) var animation_name

var knight: KinematicBody2D

func enter() -> void:
	knight.animations.play(animation_name) #line 11
	
func exit() -> void:
	pass
	
func _physics_process(delta):
	return State.null
