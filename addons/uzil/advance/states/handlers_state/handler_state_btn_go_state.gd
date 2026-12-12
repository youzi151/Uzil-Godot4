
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
	
	var btn : Node = dict_util.get_with_fallbacks(state.data, ["btn_go_state.btn", "btn"], null)
	if btn == null : return
	
	var binded_on_clicked : Callable = self._on_clicked.bind(runtime, state)
	btn.pressed.connect(binded_on_clicked)
	runtime.vars(state).set_var("binded_on_clicked", binded_on_clicked)

## 當 狀態 離開
func on_exit (runtime, state) :
	var dict_util = UREQ.acc(&"Uzil:Util").dict
	
	var data : Dictionary = state.data
	
	var vars = runtime.vars(state)
	if not vars.has_var("binded_on_clicked") : return
	var binded_on_clicked : Callable = vars.get_var("binded_on_clicked")
	vars.del_var("binded_on_clicked")
	
	var btn : Node = dict_util.get_with_fallbacks(state.data, ["btn_go_state.btn", "btn"], null)
	if btn != null : 
		btn.pressed.disconnect(binded_on_clicked)

# Public =====================

# Private ====================

func _on_clicked (runtime, state) :
	var dict_util = UREQ.acc(&"Uzil:Util").dict
	var vars = runtime.vars(state)
	if vars.get_var("binded_on_clicked", null) == null :
		return
	var next_state : String = dict_util.get_with_fallbacks(state.data, ["btn_go_state.go_state", "go_state"], null)
	runtime.go_state(next_state)
