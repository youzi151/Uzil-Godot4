
# Variable ===================

# GDScript ===================

# Extends ====================

# Interface ==================

## 初始化設置
func setup (runtime, state) :
	pass

## 推進
func process (runtime, state, _dt) :
	var data : Dictionary = state.data
	var dict_util = UREQ.acc(&"Uzil:Util").dict
	var msg = dict_util.get_with_fallbacks(data, ["print.msg_process", "msg_process"], null)
	if msg != null:
		G.print(msg)

## 當 狀態 進入
func on_enter (runtime, state) :
	var data : Dictionary = state.data
	var dict_util = UREQ.acc(&"Uzil:Util").dict
	var msg = dict_util.get_with_fallbacks(data, ["print.msg_enter", "msg_enter"], null)
	if msg != null:
		G.print(msg)

## 當 狀態 離開
func on_exit (runtime, state) :
	var data : Dictionary = state.data
	var dict_util = UREQ.acc(&"Uzil:Util").dict
	var msg = dict_util.get_with_fallbacks(data, ["print.msg_exit", "msg_exit"], null)
	if msg != null:
		G.print(msg)

# Public =====================

# Private ====================
