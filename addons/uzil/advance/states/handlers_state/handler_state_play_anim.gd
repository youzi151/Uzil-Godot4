
# Variable ===================

# GDScript ===================

# Extends ====================

# Interface ==================

## 初始化設置
func setup (runtime, state) :
	pass

## 推進
func process (runtime, state, _dt) :
	pass

## 當 狀態 進入
func on_enter (runtime, state) :
	var data : Dictionary = state.data
	var dict_util = UREQ.acc(&"Uzil:Util").dict
	var player = dict_util.get_with_fallbacks(data, ["play_anim.player", "player"], null)
	if player == null : return
	var anim : StringName = dict_util.get_with_fallbacks(data, ["play_anim.anim", "anim"], "")
	if anim.is_empty() : return
	player.play(&"RESET")
	player.play(anim)

## 當 狀態 離開
func on_exit (runtime, state) :
	pass

# Public =====================

# Private ====================
