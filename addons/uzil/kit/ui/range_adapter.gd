@tool
extends Node

# Variable ===================

@export
var enabled : bool = true

@export
var src_range : Range
@export
var dst_range : Range
@export
var dst_min : float = 0.0
@export
var dst_max : float = 100.0

# GDScript ===================

# Called when the node enters the scene tree for the first time.
func _ready () :
	pass

## Called every frame. 'delta' is the elapsed time since the previous frame.
func _process (_dt) :
	if Engine.is_editor_hint() :
		if self.src_range == null or self.dst_range == null :
			return
	if self.enabled :
		self.dst_range.value = self.dst_min + ((self.dst_max - self.dst_min) * self.src_range.ratio)

# Extends ====================

# Interface ==================

# Public =====================

# Private ====================
