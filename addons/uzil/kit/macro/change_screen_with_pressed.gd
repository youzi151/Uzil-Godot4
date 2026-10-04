extends Node

## 長壓切換螢幕

# Variable ===================

## 所需按壓時間
@export
var hold_time : float = 1.0

var _lmb_hold_timer := 0.0
var _lmb_triggered := false

var _rmb_hold_timer := 0.0
var _rmb_triggered := false

# GDScript ===================

# Called when the node enters the scene tree for the first time.
func _ready () :
	pass

## Called every frame. 'delta' is the elapsed time since the previous frame.
func _process (dt: float) :
	var is_lmb_pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	var is_rmb_pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	
	# Left Mouse Button (LMB)
	if is_lmb_pressed:
		if not _lmb_triggered:
			_lmb_hold_timer += dt
			if _lmb_hold_timer >= hold_time:
				_change_screen(1)
				_lmb_triggered = true
	else:
		_lmb_hold_timer = 0.0
		_lmb_triggered = false
		
	# Right Mouse Button (RMB)
	if is_rmb_pressed:
		if not _rmb_triggered:
			_rmb_hold_timer += dt
			if _rmb_hold_timer >= hold_time:
				_change_screen(-1)
				_rmb_triggered = true
	else:
		_rmb_hold_timer = 0.0
		_rmb_triggered = false

# Extends ====================

# Interface ==================

# Public =====================

# Private ====================

func _change_screen (offset: int) :
	var options = UREQ.acc(&"Uzil:options")
	if options == null or options.display == null:
		return
		
	var count := DisplayServer.get_screen_count()
	if count <= 1:
		return
		
	# Get current screen index
	var screen_idx : int = options.display.get_window_screen("")
	
	# Calculate new screen index with wrapping
	var next_screen := screen_idx + offset
	if next_screen >= count:
		next_screen = 0
	elif next_screen < 0:
		next_screen = count - 1
		
	options.display.set_window_screen(next_screen)
	options.display.apply()
