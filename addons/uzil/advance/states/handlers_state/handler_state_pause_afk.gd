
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
	
	var active_flag : String = dict_util.get_with_fallbacks(state.data, ["pause_afk.active_flag", "active_flag"], "")
	if not active_flag.is_empty() :
		if G.flags.get(active_flag, true) == false :
			return
	
	var condition_id = dict_util.get_with_fallbacks(state.data, ["pause_afk.condition_id", "condition_id"], null)
	if condition_id == null : return
	
	var vars = runtime.vars("_condition_afk_%s" % [condition_id])
	vars.set_var("is_counting", false)
	vars.set_var("afk_sec", 0.0)

## 當 狀態 離開
func on_exit (runtime, state) :
	var dict_util = UREQ.acc(&"Uzil:Util").dict
	
	var active_flag : String = dict_util.get_with_fallbacks(state.data, ["pause_afk.active_flag", "active_flag"], "")
	if not active_flag.is_empty() :
		if G.flags.get(active_flag, true) == false :
			return
	
	var condition_id = dict_util.get_with_fallbacks(state.data, ["pause_afk.condition_id", "condition_id"], null)
	if condition_id == null : return
	
	var vars = runtime.vars("_condition_afk_%s" % [condition_id])
	vars.set_var("afk_sec", 0.0)
	vars.set_var("is_counting", true)

# Public =====================

# Private ====================
