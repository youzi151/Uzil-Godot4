## UzKeyboard 虛擬鍵盤
##
## 精簡場景宿主 + 依語言介面動態產生按鍵與候選.
## 類別腳本經 Autoload UzKeyboard 索引.

extends Control

# Variable ===================

## 送出字串
var on_commit : Callable
## 組字已空仍退格
var on_backspace : Callable

## 語言包資料夾名 (langs/{lang_pack}/register.gd)
@export
var lang_pack : StringName = &""

## 目前語言
var _lang = null

## 組字顯示
var _composition_label : Label = null
## 候選宿主
var _candidates_host : Control = null
## 按鍵宿主
var _keys_host : Control = null
## 功能鍵宿主
var _fn_host : Control = null

# GDScript ===================

func _ready () :
	self._setup_ui()
	self._rebuild_fn_keys()
	if self._lang == null and self.lang_pack != &"" :
		var lang_id : StringName = UZKeyboard.load_lang_pack(self.lang_pack)
		if lang_id == &"" :
			lang_id = self.lang_pack
		self.set_lang(lang_id)

# Public =====================

## 顯示
func show_keyboard () -> void :
	self.visible = true

## 隱藏
func hide_keyboard () -> void :
	self.visible = false

## 設置送出
func set_commit_handler (cb : Callable) -> void :
	self.on_commit = cb

## 註冊語言
func register_lang (id : StringName, script) -> void :
	UZKeyboard.import_lang_script(id, script)

## 切換語言 (重建鍵盤)
func set_lang (id : StringName) -> void :
	var lang = UZKeyboard.new_lang(id)
	if lang == null :
		push_warning("uzkeyboard unknown lang: " + str(id))
		return
	self._lang = lang
	self._rebuild_keys()
	self._apply_lang_view()

## 選候選
func select_candidate (index : int) -> void :
	var text = self._lang_call("select", [index], "")
	self._apply_lang_view()
	self._emit_commit(str(text))

# Private ====================

func _idx () :
	return self.get_tree().root.get_node("UzKeyboard")

func _setup_ui () -> void :
	if self._keys_host != null :
		return
	
	self.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	self.anchor_top = 0.5
	
	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 6)
	self.add_child(vbox)
	
	var spacing := Control.new()
	spacing.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacing.size_flags_stretch_ratio = 1.0
	vbox.add_child(spacing)
	
	self._composition_label = Label.new()
	self._composition_label.add_theme_font_size_override("font_size", 20)
	vbox.add_child(self._composition_label)
	
	var candidates := ScrollContainer.new()
	candidates.custom_minimum_size = Vector2(0, 48)
	candidates.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(candidates)
	self._candidates_host = candidates
	
	self._keys_host = VBoxContainer.new()
	self._keys_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	self._keys_host.add_theme_constant_override("separation", 4)
	vbox.add_child(self._keys_host)
	
	self._fn_host = HBoxContainer.new()
	self._fn_host.add_theme_constant_override("separation", 8)
	vbox.add_child(self._fn_host)

func _rebuild_fn_keys () -> void :
	if self._fn_host == null :
		return
	self._clear_children(self._fn_host)
	self._fn_host.add_child(self._make_fn_btn("退格", self._on_backspace_pressed))
	self._fn_host.add_child(self._make_fn_btn("清除", self._on_clear_pressed))
	self._fn_host.add_child(self._make_fn_btn("隱藏", self.hide_keyboard))

func _rebuild_keys () -> void :
	if self._keys_host == null or self._lang == null :
		return
	self._clear_children(self._keys_host)
	var layout = self._lang_call("get_layout", [], [])
	if typeof(layout) != TYPE_ARRAY :
		return
	for row_data in layout :
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for key_data in row_data :
			if typeof(key_data) != TYPE_DICTIONARY :
				continue
			var btn := Button.new()
			btn.text = str(key_data.get("label", ""))
			btn.focus_mode = Control.FOCUS_NONE
			btn.custom_minimum_size = Vector2(40, 44)
			btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var key_id : StringName = StringName(str(key_data.get("id", "")))
			btn.pressed.connect(self._on_lang_key_pressed.bind(key_id))
			row.add_child(btn)
		self._keys_host.add_child(row)

func _on_lang_key_pressed (key_id : StringName) -> void :
	var state = self._lang_call("handle_key", [key_id], null)
	self._apply_handle_state(state)

func _on_backspace_pressed () -> void :
	var before : String = str(self._lang_call("get_composition", [], ""))
	if before == "" :
		self._emit_backspace_empty()
		return
	var state = self._lang_call("backspace", [], null)
	if state == null :
		self._apply_lang_view()
		return
	self._apply_handle_state(state)

func _on_clear_pressed () -> void :
	self._lang_call("clear", [], null)
	self._apply_state("", [])

func _apply_state (composition : String, candidates) -> void :
	if self._composition_label != null :
		self._composition_label.text = composition
	var list : Array = candidates if typeof(candidates) == TYPE_ARRAY else []
	if self._candidates_host != null :
		UZKeyboard.Candidates.rebuild(self._candidates_host, list, self.select_candidate)

func _emit_commit (text : String) -> void :
	if text == "" :
		return
	if self.on_commit.is_valid() :
		self.on_commit.call(text)

func _emit_backspace_empty () -> void :
	if self.on_backspace.is_valid() :
		self.on_backspace.call()

func _make_fn_btn (label : String, cb : Callable) -> Button :
	var btn := Button.new()
	btn.text = label
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(64, 40)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.pressed.connect(cb)
	return btn

func _clear_children (node : Node) -> void :
	var children := node.get_children()
	for child in children :
		node.remove_child(child)
		child.free()

## 語言 duck-typed 呼叫. 無方法則略過; 無方法時可讀同名屬性
func _lang_call (method_name : String, args : Array = [], default_val = null) :
	if self._lang == null :
		return default_val
	if self._lang.has_method(method_name) :
		return self._lang.callv(method_name, args)
	if args.is_empty() and method_name in self._lang :
		return self._lang.get(method_name)
	return default_val

func _apply_lang_view () -> void :
	self._apply_state(
		str(self._lang_call("get_composition", [], "")),
		self._lang_call("get_candidates", [], [])
	)

func _apply_handle_state (state) -> void :
	if typeof(state) != TYPE_DICTIONARY :
		self._apply_lang_view()
		return
	var composition = state.get("composition", self._lang_call("get_composition", [], ""))
	var candidates = state.get("candidates", self._lang_call("get_candidates", [], []))
	self._apply_state(str(composition), candidates)
	if state.has("commit") :
		self._emit_commit(str(state["commit"]))
