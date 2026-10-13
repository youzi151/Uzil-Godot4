extends Node

## PageCard.CardTarget.Bgmplay 頁面卡 目標背景音樂
##
## 作為 Card 的 target. 啟用時對指定 bgmplay 登記音效鍵, 關閉時移除.
##

# Variable ===================

## 對應 bgmplay 的 key, 存取路徑為 Uzil:bgmplay.<inst_key>
@export
var inst_key : String = ""

## 音效鍵 (配置鍵或檔案路徑)
@export
var audio_key : String = ""

@export
var biduser : String = ""

@export
var priority : int = 0

# GDScript ===================

# Extends ====================

# Interface ==================

## 啟用卡片
func _card_active (_options: Dictionary) :
	var bgmplay = self._get_bgmplay()
	if bgmplay == null : return
	bgmplay.set_bgm(self._get_bid_user(), self.audio_key, self.priority)

## 關閉卡片
func _card_deactive (_options: Dictionary) :
	var bgmplay = self._get_bgmplay()
	if bgmplay == null : return
	bgmplay.clear_bgm(self._get_bid_user())

# Public =====================

# Private ====================

func _get_bid_user () :
	return self.biduser if not self.biduser.is_empty() else self

func _get_bgmplay () :
	if self.inst_key.is_empty() :
		push_warning("[pagecard_card_target_bgmplay] inst_key is empty")
		return null
	
	var route := StringName("Uzil:bgmplay.%s" % self.inst_key)
	var bgmplay = UREQ.acc(route)
	if bgmplay == null :
		push_warning("[pagecard_card_target_bgmplay] %s not found" % route)
		return null
	return bgmplay
