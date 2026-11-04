extends Control

# Variable ===================

## 滑鼠位置
var _mouse_pos : Vector2 = Vector2.ZERO
## 滑鼠位置(已轉換)
var _mouse_pos_converted : Vector2 = Vector2.ZERO

# GDScript ===================

func _ready () :
	# 設置 到 此節點所在視圖 的 對應實例
	var util = UREQ.acc(&"Uzil:Util")
	util.viewport_content.reg_inst(self.get_viewport(), self)

## 輸入 (蒐集資訊)
func _input (event: InputEvent) :
	if not (event is InputEventMouse) :
		return
	var viewport : Viewport = self.get_viewport()
	self._mouse_pos = event.position
	self._mouse_pos_converted = self._mouse_pos / Vector2(viewport.size) * Vector2(self.size)


# Extends ====================

# Interface ==================

# Public =====================

## 取得 滑鼠位置
func get_mouse_position () :
	return self._mouse_pos

## 取得 轉換過的滑鼠位置
func get_mouse_position_converted () :
	return self._mouse_pos_converted

## 取得 滑鼠位置百分比
func get_mouse_position_percent () :
	return self._mouse_pos / self.get_viewport().size

## 轉換矩形
func convert_rect (rect: Rect2) :
	var temp : Vector2 = self.size / Vector2(self.get_viewport().size)
	return Rect2(rect.position * temp, rect.size * temp)

# Private ====================
