@tool
extends Node

## 設置模式
enum SetMode {
	## ID
	ID, 
	## 配置
	PRESET,
}

# Variable ===================

## 來源模式
@export
var set_mode : SetMode = SetMode.PRESET :
	set (value) :
		set_mode = value
		self.notify_property_list_changed()

@export
var cfg_path : String = "audio.cfg"

# GDScript ===================

# Called when the node enters the scene tree for the first time.
func _ready () :
	if Engine.is_editor_hint() : return
	self.load_cfg()

# Extends ====================

# Interface ==================

# Public =====================

func load_cfg () :
	
	var audio_mgr = UREQ.acc(&"Uzil:audio_mgr")
	
	# 讀入 設定檔
	var user_save = UREQ.acc(&"Uzil:user_save")
	var config = user_save.config.read(self.cfg_path)
	
	match self.set_mode :
		SetMode.ID:
			for key in config.keys() :
				var each_cfg : Dictionary = config[key]
				audio_mgr.request(key, each_cfg["file"], each_cfg)
		SetMode.PRESET:
			for key in config.keys() :
				var each_cfg : Dictionary = config[key]
				audio_mgr.set_preset(key, each_cfg)
		
# Private ====================
