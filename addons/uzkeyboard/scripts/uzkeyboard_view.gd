## UzKeyboard.View 介面 (參考, 非必繼承)
##
## 組字 / 候選 / 按鍵 不必同一物件, 也不必 extends 本腳本.
## 鍵盤以 has_method 呼叫, 缺方法則略過 (可改走預設 ViewDefault).

extends RefCounted

# Variable ===================

# GDScript ===================

# Extends ====================

# Interface ==================

## 組字顯示
func set_text (_txt : String) -> void :
	pass

## 候選. on_select(index)
func set_candidates (_candi_arr : Array, _on_select : Callable) -> void :
	pass

## 按鍵列 (含殼層 backspace / clear / hide). on_key(key_id)
## layout 為列的陣列, 每鍵 {id, label, kind}
func bind_keys (_layout : Array, _on_key : Callable) -> void :
	pass

# Public =====================

# Private ====================
