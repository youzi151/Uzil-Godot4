extends Node

## Bgmplay 背景音樂播放
##
## 以競標數值決定要播放的音效鍵, 並透過 Audio.Mgr 操作對應的音效物件.
## 每個音效鍵各有一個音效物件, id 為 _pagecard.bgmplay.<bgmplay id>.<音效鍵>.
## 以自身 id 綁定至 UREQ, 路徑為 Uzil:bgmplay.<id>.
##

# Variable ===================

## 實例Key, 對應 UREQ 路徑 Uzil:bgmplay.<inst_key>
@export
var inst_key : String = ""

## 音效鍵 競標數值
var bid_val = null

## 此播放器建立或接手過的音效物件 id
var _managed_audio_ids : Array[String] = []

var _bound_route : StringName = &""

# GDScript ===================

func _init () :
	self.bid_val = UREQ.acc(&"Uzil:Core.BidVal").new()
	self.bid_val.set_default("")
	self.bid_val.on_update.on(self._on_bid_update)

func _enter_tree () :
	var access_id : StringName = "bgmplay"
	if not self.inst_key.is_empty() : 
		access_id = "bgmplay.%s" % self.inst_key
		
	UREQ.bind(&"Uzil", access_id, self)
	self._bound_route = StringName("Uzil:%s" % access_id)
	
	self._on_bid_update(null)

func _exit_tree () :
	if self._bound_route.is_empty() : return
	
	var audio_mgr = UREQ.acc(&"Uzil:audio_mgr")
	if audio_mgr != null :
		self._release_managed(audio_mgr)
	
	UREQ.unbind(self._bound_route)
	self._bound_route = &""

# Extends ====================

# Interface ==================

# Public =====================

## 註冊使用者的音效鍵
func set_bgm (user, key, priority := 0) :
	self.bid_val.set_data(user, key, priority)

## 移除使用者, 讓較低優先度的音效接手
func clear_bgm (user) :
	return self.bid_val.del_data(user)

# Private ====================

func _audio_obj_id (bgm_audio_id : String) -> String :
	return "_pagecard.bgmplay.%s.%s" % [self.inst_key, bgm_audio_id]

func _bid_key () -> String :
	var key = self.bid_val.current()
	if key == null :
		return ""
	return str(key)

func _remember_audio (audio_obj_id : String) :
	if self._managed_audio_ids.has(audio_obj_id) : return
	self._managed_audio_ids.push_back(audio_obj_id)

func _stop_managed (audio_mgr, except_id := "") :
	for each_id in self._managed_audio_ids :
		if each_id == except_id : continue
		if audio_mgr.is_exist(each_id) :
			audio_mgr.stop(each_id)

func _release_managed (audio_mgr) :
	for each_id in self._managed_audio_ids :
		if audio_mgr.is_exist(each_id) :
			audio_mgr.release(each_id)
	self._managed_audio_ids.clear()

func _on_bid_update (_ctrlr) :
	var key := self._bid_key()
	
	var audio_mgr = UREQ.acc(&"Uzil:audio_mgr")
	if audio_mgr == null :
		push_warning("[bgmplay] Uzil:audio_mgr not found")
		return
	
	if key == "" :
		self._stop_managed(audio_mgr)
		return
	
	var audio_obj_id := self._audio_obj_id(key)
	
	if not audio_mgr.is_exist(audio_obj_id) :
		var data := {}
		var preset = audio_mgr.get_preset(key)
		if preset == null or not preset.has("bus") :
			data["bus"] = "BGM"
		if preset == null or not preset.has("loop") :
			data["loop"] = true
		
		var audio_obj = await audio_mgr.request(audio_obj_id, key, data)
		if self._bid_key() != key : return
		if audio_obj == null : return
		self._remember_audio(audio_obj_id)
	else :
		self._remember_audio(audio_obj_id)
	
	self._stop_managed(audio_mgr, audio_obj_id)
	audio_mgr.play(audio_obj_id)
