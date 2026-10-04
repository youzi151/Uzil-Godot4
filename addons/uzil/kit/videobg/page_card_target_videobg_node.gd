extends Node

## PageCard.TargetVideoBG_Node 頁面卡 目標影片背景 節點
## 
## 作為Card的target, 當啟用時對VideoBackground播放特定影片, 關閉時停止.
##

# Variable ===================

@export
var video_bg_node : Node

@export
var video_name : String

var _is_playing := false

# GDScript ===================

func _ready () :
	pass

# Interface ==================

## 啟用卡片
func _card_active (_options: Dictionary) :
	if self._is_playing : return
	self.video_bg_node.play(self.video_name)
	self._is_playing = true

## 關閉卡片
func _card_deactive (_options: Dictionary) :
	if not self._is_playing : return
	if self.video_bg_node.current == self.video_name :
		self.video_bg_node.stop()
	self._is_playing = false

# Public =====================

# Private ====================
