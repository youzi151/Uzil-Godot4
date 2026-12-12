extends Node


# Variable ===================

# cmdargs > env > cfg


## 是否從命令列參數取得
@export
var from_cmdargs : bool = true

## 指定 環境變數列表
@export
var from_env : Array = []

## 指定 設定檔路徑
@export
var from_cfg : String = "flags.cfg"

## 是否轉換名稱
@export
var convert_naming : bool = true


# GDScript ===================

# Called when the node enters the scene tree for the first time.
func _ready () :
	
	# 指定 設定檔 路徑
	if not self.from_cfg.is_empty() :
		var user_save = UREQ.acc(&"Uzil:user_save")
		var cfgs = user_save.config.read(self.from_cfg)
		if cfgs != null :
			# 設定檔 內 key vale 逐一設置flag
			for key in cfgs :
				self._set_flag(key, cfgs[key])
	
	# 指定 環境變數 名稱
	for each in self.from_env :
		if OS.has_environment(each) :
			self._set_flag(each, str_to_var(OS.get_environment(each)))
	
	# 若 開啟 從命令列參數 取得
	if self.from_cmdargs :
		var cmdargs := OS.get_cmdline_user_args()
		for arg : String in cmdargs :
			var splited := arg.split("=", true, 1)
			match splited.size() :
				1 :
					self._set_flag(splited[0], true)
				2 :
					self._set_flag(splited[0], str_to_var(splited[1]))

## Called every frame. 'delta' is the elapsed time since the previous frame.
func _process (_dt) :
	pass

# Extends ====================

# Interface ==================

# Public =====================

# Private ====================

func _set_flag (name: String, val) :
	if self.convert_naming :
		if name.begins_with("--") :
			name = name.right(-2)
		name = name.to_lower()
		name = name.replace("-", "_")
	G.flags.set(name, val)
