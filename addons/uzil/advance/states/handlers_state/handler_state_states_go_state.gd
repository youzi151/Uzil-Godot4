
# Variable ===================

# GDScript ===================

# Extends ====================

# Interface ==================

## 當 狀態 進入
func on_enter (runtime, state) :
	var data : Dictionary = state.data
	
	var dict_util = UREQ.acc(&"Uzil:Util").dict
	
	var states_mgr = UREQ.acc(&"Uzil:states_mgr")
	var states_inst_key : String = dict_util.get_with_fallbacks(data, ["states_go_state.inst_key", "inst_key"], null)
	if states_inst_key == null : return
	var states_inst = states_mgr.inst(states_inst_key)
	
	var state_id = dict_util.get_with_fallbacks(data, ["states_go_state.state", "state"], null)
	if state_id == null : return
	
	var runtime_idx = dict_util.get_with_fallbacks(data, ["states_go_state.runtime_idx", "runtime_idx"], 0)
	
	var states_runtime = states_inst.runtimes[runtime_idx]
	states_runtime.go_state.call_deferred(state_id)

# Public =====================

# Private ====================
