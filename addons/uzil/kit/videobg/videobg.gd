extends Node

# Variable ===================

## 影片播放器
@export
var video_stream_player : VideoStreamPlayer = null

## 設定檔 路徑
@export
var video_config_path : String = "videos.cfg"

## 影片
var id_to_video_data : Dictionary = {}

## 是否已經預載
var is_preloaded : bool = false

## 當前影片
var current : String = ""

## 影片鍵 競標數值
var _video_key_bidval = null

# GDScript ===================

func _init () :
	self._video_key_bidval = UREQ.acc(&"Uzil:Core.BidVal").new()
	self._video_key_bidval.set_default("")

# Called when the node enters the scene tree for the first time.
func _ready () :
	var window : Window = self.get_tree().root
	if OS.has_feature("pc") :
		if window.content_scale_mode == Window.CONTENT_SCALE_MODE_VIEWPORT :
			push_warning("%s%s%s" % [
				"[video_background]",
				"\nwindow.content_scale_mode == viewport",
				"\nmay cause blackscreen when resize window on pc.",
			])
	elif OS.has_feature("web") :
		if window.content_scale_mode != Window.CONTENT_SCALE_MODE_VIEWPORT :
			push_warning("%s%s%s" % [
				"[video_background]",
				"\n[video_background] window.content_scale_mode != viewport",
				"\nmay cause performance slow on web.",
			])
	# 依照 設定檔 預載
	if not self.video_config_path.is_empty() :
		self.preload_videos(self.video_config_path)
	
	self._video_key_bidval.on_update.on(self._on_video_key_update)

## Called every frame. 'delta' is the elapsed time since the previous frame.
func _process (_dt) :
	pass

# Extends ====================

# Interface ==================

# Public =====================

## 預載影片
func preload_videos (config_file_path : String) :
	var user_save = UREQ.acc(&"Uzil:user_save")
	
	var configs = user_save.config.read(config_file_path)
	if configs == null : return
	
	var res_inst = UREQ.acc(&"Uzil:res")
	for key in configs :
		var video_stream : VideoStreamTheora = VideoStreamTheora.new()
		var video_cfg : Dictionary = configs[key]
		if not video_cfg.has("file") : continue
			
		var video_data : Dictionary = video_cfg.duplicate()
		
		# 僅限載入 res:// 資源
		var file_path : String = res_inst.get_file_path_if_is(video_cfg["file"], true)
		video_stream.file = file_path
		
		video_data["video_stream"] = video_stream
		
		self.id_to_video_data[key] = video_data
	
	self.is_preloaded = true

## 註冊使用者的影片鍵
func set_video (user, key, priority := 0) :
	self._video_key_bidval.set_data(user, key, priority)

## 移除使用者, 讓較低優先度的影片接手
func clear_video (user) :
	self._video_key_bidval.del_data(user)

## 播放
func play (key : String) :
	#G.print("[video_background] play:%s" % [key])
	self.video_stream_player.stop()
	
	if not self.is_preloaded :
		self.preload_videos(self.video_config_path)
	
	if not self.id_to_video_data.has(key) :
		G.print("video_background : video[%s] not exist" % [key])
		return
	
	var video_data : Dictionary = self.id_to_video_data[key]
	var stream = video_data["video_stream"]
	
	if video_data.has("loop") :
		self.video_stream_player.loop = video_data["loop"]
	else :
		self.video_stream_player.loop = false
	
	self.video_stream_player.stream = stream
	self.video_stream_player.play()
	
	self.current = key

## 停止
func stop () :
	self.video_stream_player.stop()
	self.current = ""

## 恢復
func resume () :
	self.video_stream_player.paused = false

## 暫停
func pause () :
	self.video_stream_player.paused = true

# Private ====================

func _on_video_key_update (_ctrlr) :
	var key = self._video_key_bidval.current()
	if key == null :
		key = ""
	else :
		key = str(key)
	
	if key == self.current : return
	
	if key == "" :
		self.stop()
	else :
		self.play(key)
