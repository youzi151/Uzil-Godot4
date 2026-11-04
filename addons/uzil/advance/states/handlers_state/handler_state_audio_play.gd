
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
	
	var audio_mgr = UREQ.acc(&"Uzil:audio_mgr")
	var dict_util = UREQ.acc(&"Uzil:Util").dict
	
	var delay : int = dict_util.get_with_fallbacks(data, ["audio_play.delay", "delay"], 0)
	if delay > 0 :
		await UREQ.acc(&"Uzil:invoker").wait(delay)
	
	var audio_data : Dictionary = dict_util.get_with_fallbacks(data, ["audio_play.audio_data", "audio_data"], {})
	
	var audio_id : String = dict_util.get_with_fallbacks(data, ["audio_play.audio_id", "audio_id"], "")
	if not audio_id.is_empty() : 
		audio_mgr.play(audio_id, audio_data)
		return
	
	var audio_key : String = dict_util.get_with_fallbacks(data, ["audio_play.audio_key", "audio_key"], "")
	if not audio_key.is_empty() : 
		audio_mgr.emit(audio_key, audio_data)
		return
	

## 當 狀態 離開
func on_exit (runtime, state) :
	pass


# Public =====================

# Private ====================
