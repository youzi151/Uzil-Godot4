@tool
extends Node

# Variable ===================

@export
var is_enabled := true

@export
var range : Range

@export
var target : Control

@export
var pos_start : Vector2

@export
var pos_end : Vector2

# GDScript ===================

# Called when the node enters the scene tree for the first time.
func _ready () :
	pass

## Called every frame. 'delta' is the elapsed time since the previous frame.
func _process (_dt) :
	if Engine.is_editor_hint() :
		if self.range == null or self.target == null : return
	self.target.position = self.pos_start.lerp(self.pos_end, self.range.ratio)

# Extends ====================

# Interface ==================

# Public =====================

# Private ====================
