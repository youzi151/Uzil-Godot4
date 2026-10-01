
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
	var dict_util = UREQ.acc(&"Uzil:Util").dict
	
	var condition_id = dict_util.get_with_fallbacks(state.data, ["condition_wait_sec.condition_id", "condition_id"], null)
	if condition_id == null : return
	
	var vars = runtime.vars("_condition_wait_sec_%s" % [condition_id])
	vars.set_var("is_counting", true)
	vars.set_var("wait_sec", 0.0)

## 當 狀態 離開
func on_exit (runtime, state) :
	var dict_util = UREQ.acc(&"Uzil:Util").dict
	
	var condition_id = dict_util.get_with_fallbacks(state.data, ["condition_wait_sec.condition_id", "condition_id"], null)
	if condition_id == null : return
	runtime.remove_vars("_condition_wait_sec_%s" % [condition_id])

# Public =====================

# Private ====================
