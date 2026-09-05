## UzKeyboard.ViewDefault 預設畫面
##
## 動態產生組字列、候選列、按鍵區. 僅在被呼叫的方法上長對應子樹.

extends Control

# Variable ===================

## 根垂直列
var _vbox : VBoxContainer = null
## 上方留白
var _spacer : Control = null
## 組字
var _composition_label : Label = null
## 候選宿主
var _candidates_host : Control = null
## 按鍵宿主
var _keys_host : Control = null

# GDScript ===================

# Public =====================

## 組字顯示
func set_text (txt : String) -> void :
	self._ensure_composition()
	self._composition_label.text = txt

## 候選
func set_candidates (candi_arr : Array, on_select : Callable) -> void :
	self._ensure_candidates()
	UZKeyboard.Candidates.rebuild(self._candidates_host, candi_arr, on_select)

## 按鍵 (含殼層功能鍵)
func bind_keys (layout : Array, on_key : Callable) -> void :
	self._ensure_keys()
	self._clear_children(self._keys_host)
	if typeof(layout) != TYPE_ARRAY :
		return
	for row_data in layout :
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if typeof(row_data) != TYPE_ARRAY :
			continue
		for key_data in row_data :
			if typeof(key_data) != TYPE_DICTIONARY :
				continue
			var btn := Button.new()
			btn.text = str(key_data.get("label", ""))
			btn.focus_mode = Control.FOCUS_NONE
			btn.custom_minimum_size = Vector2(40, 44)
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var key_id : StringName = StringName(str(key_data.get("id", "")))
			if on_key.is_valid() :
				btn.pressed.connect(on_key.bind(key_id))
			row.add_child(btn)
		self._keys_host.add_child(row)

# Private ====================

func _ensure_root () -> void :
	if self._vbox != null :
		return
	self.set_anchors_preset(Control.PRESET_FULL_RECT)
	self._vbox = VBoxContainer.new()
	self._vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	self._vbox.add_theme_constant_override("separation", 6)
	self.add_child(self._vbox)
	self._spacer = Control.new()
	self._spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	self._spacer.size_flags_stretch_ratio = 1.0
	self._vbox.add_child(self._spacer)

func _ensure_composition () -> void :
	if self._composition_label != null :
		return
	self._ensure_root()
	self._composition_label = Label.new()
	self._composition_label.add_theme_font_size_override("font_size", 20)
	self._vbox.add_child(self._composition_label)
	self._restack()

func _ensure_candidates () -> void :
	if self._candidates_host != null :
		return
	self._ensure_root()
	var candidates := ScrollContainer.new()
	candidates.custom_minimum_size = Vector2(0, 48)
	candidates.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	self._vbox.add_child(candidates)
	self._candidates_host = candidates
	self._restack()

func _ensure_keys () -> void :
	if self._keys_host != null :
		return
	self._ensure_root()
	self._keys_host = VBoxContainer.new()
	self._keys_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	self._keys_host.add_theme_constant_override("separation", 4)
	self._vbox.add_child(self._keys_host)
	self._restack()

func _restack () -> void :
	if self._vbox == null :
		return
	var order : Array = []
	if self._spacer != null :
		order.append(self._spacer)
	if self._composition_label != null :
		order.append(self._composition_label)
	if self._candidates_host != null :
		order.append(self._candidates_host)
	if self._keys_host != null :
		order.append(self._keys_host)
	for i in order.size() :
		self._vbox.move_child(order[i], i)

func _clear_children (node : Node) -> void :
	var children := node.get_children()
	for child in children :
		node.remove_child(child)
		child.free()
