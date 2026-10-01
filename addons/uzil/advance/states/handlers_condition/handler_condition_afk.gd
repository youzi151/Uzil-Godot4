
# Variable ===================

# GDScript ===================

# Extends ====================

# Interface ==================

## 初始化設置
func setup (runtime, condition) :
	pass

## 推進
func process (runtime, condition, _dt) :
	var vars_key = "_condition_afk_%s" % [condition.id]
	var vars = runtime.vars(vars_key)
	var is_counting : bool = vars.get_var("is_counting", true)
	if not is_counting : return
	
	var afk_time : float = vars.get_var("afk_sec", 0.0)
	if Input.is_anything_pressed() :
		afk_time = 0.0
	else :
		afk_time += _dt
	vars.set_var("afk_sec", afk_time)

## 是否通過
func is_pass (runtime, transition, condition) :
	if not condition.data.has("max_sec") : return false
	var vars_key = "_condition_afk_%s" % [condition.id]
	var vars = runtime.vars(vars_key)
	var is_counting : bool = vars.get_var("is_counting", true)
	if not is_counting : return false
	
	var afk_time : float = vars.get_var("afk_sec", 0.0)
	if afk_time > condition.data["max_sec"] :
		return true
	
	return false

# Public =====================

# Private ====================
