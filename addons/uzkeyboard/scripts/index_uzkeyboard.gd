extends Node

# desc ==========

## 索引 UzKeyboard 虛擬鍵盤
##
## 集中載入類別腳本. 語言實作以名稱註冊.
## 經 Autoload 存取自身, 其他腳本不需知道索引腳本路徑.

# Variable ===================

## 路徑
var SCRIPT_PATH : String = "res://addons/uzkeyboard/scripts"

## 根路徑
var ROOT_PATH : String = "res://addons/uzkeyboard"

## 版本
const VERSION := "0.1.0"

## 預設注音字典
var DEFAULT_ZHUYIN_DICT : String = "res://addons/uzkeyboard/data/bpmf.json"

## 鍵盤
var Keyboard
## 語言介面
var Lang
## 候選列
var Candidates
## 注音字典
var DictZhuyin

## 語言 名稱:腳本
var name_to_lang_script := {}

## 自帶 語言 腳本 (名稱:腳本路徑)
var default_lang_scripts := {
	"zhuyin": "langs/uzkeyboard_lang_zhuyin.gd",
}

## 是否已經初始化
var _is_indexed := false

# GDScript ===================

func _ready () :
	self.index()

# Public =====================

## 建立索引
func index () :
	if self._is_indexed : return self
	
	var root_node : Node = self.get_tree().root
	if root_node.has_node("UREQ") :
		
		var UREQ = root_node.get_node("UREQ")
		
		# 綁定 索引
		UREQ.gbind(&"UzKeyboard", func():
			self._uzkeyboard_init()
			return self
		, {
			"alias" : [],
		})
		
	self._uzkeyboard_init()
	
	self._is_indexed = true
	
	return self

## 匯入 語言 腳本
func import_lang_script (import_name, path_or_script) :
	self.name_to_lang_script[import_name] = path_or_script

## 取得 語言 腳本
func get_lang_script (name_or_path) :
	if not self._is_indexed : self.index()
	if self.name_to_lang_script.has(name_or_path) :
		var stored = self.name_to_lang_script[name_or_path]
		if stored is Script :
			return stored
		return G.load_script(str(stored))
	if typeof(name_or_path) == TYPE_STRING or typeof(name_or_path) == TYPE_STRING_NAME :
		var as_str := str(name_or_path)
		if as_str.begins_with("res://") :
			return G.load_script(as_str)
	if name_or_path is Script :
		return name_or_path
	return null

## 建立 語言
func new_lang (id) :
	if not self._is_indexed : self.index()
	var script = self.get_lang_script(id)
	if script == null :
		return null
	return script.new(self)

# Private ====================

func _uzkeyboard_init () :
	if self.Keyboard != null :
		return
	
	self.Keyboard = G.load_script(self.SCRIPT_PATH.path_join("uzkeyboard.gd"))
	self.Lang = G.load_script(self.SCRIPT_PATH.path_join("uzkeyboard_lang.gd"))
	self.Candidates = G.load_script(self.SCRIPT_PATH.path_join("uzkeyboard_candidates.gd"))
	self.DictZhuyin = G.load_script(self.SCRIPT_PATH.path_join("langs/uzkeyboard_dict_zhuyin.gd"))
	
	for key in self.default_lang_scripts :
		var script = G.load_script(self.SCRIPT_PATH.path_join(self.default_lang_scripts[key]))
		self.import_lang_script(key, script)
