
# Variable ===================

# GDScript ===================

# Extends ====================

# Interface ==================

## 初始化設置
func setup (runtime, condition) :
	pass

## 推進
func process (runtime, condition, _dt) :
	var vars_key = "_condition_wait_sec_%s" % [condition.id]
	var vars = runtime.vars(vars_key)
	var is_counting : bool = vars.get_var("is_counting", false)
	if not is_counting : return
	
	var wait_sec : float = vars.get_var("wait_sec", 0.0)
	wait_sec += _dt
	vars.set_var("wait_sec", wait_sec)

## 是否通過
func is_pass (runtime, transition, condition) :
	if not condition.data.has("max_sec") : return false
	var vars_key = "_condition_wait_sec_%s" % [condition.id]
	var vars = runtime.vars(vars_key)
	var is_counting : bool = vars.get_var("is_counting", false)
	if not is_counting : return false
	
	var wait_sec : float = vars.get_var("wait_sec", 0.0)
	if wait_sec > condition.data["max_sec"] :
		return true
	
	return false

# Public =====================

# Private ====================
