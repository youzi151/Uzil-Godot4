extends Node

# Variable ===================

@export
var texrect : TextureRect

@export
var loader : String = "_built_in"

@export
var srcs : Array[String] = []

# GDScript ===================

# Called when the node enters the scene tree for the first time.
func _ready () :
	var slf = self
	if self.texrect == null and slf is TextureRect :
		self.texrect = slf
	var res_inst = UREQ.acc(&"Uzil:res")
	for each in self.srcs :
		var res_info = await res_inst.hold(each, null, {"loader": self.loader})
		if res_info != null and res_info.res != null :
			self.texrect.texture = res_info.res
			break

## Called every frame. 'delta' is the elapsed time since the previous frame.
func _process (_dt) :
	pass

# Extends ====================

# Interface ==================

# Public =====================

# Private ====================
