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

@export
var biduser : String

@export
var priority : int = 0

# GDScript ===================

func _ready () :
	pass

# Interface ==================

## 啟用卡片
func _card_active (_options: Dictionary) :
	self.visible = true
	self.video_bg_node.set_video(self._get_bid_user(), self.video_name, self.priority)

## 關閉卡片
func _card_deactive (_options: Dictionary) :
	self.visible = false
	self.video_bg_node.clear_video(self._get_bid_user())

# Public =====================

# Private ====================

func _get_bid_user () :
	return self.biduser if not self.biduser.is_empty() else self
