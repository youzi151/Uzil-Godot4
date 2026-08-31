# desc ==========

## Util 公用工具
## 
## 1. 最基礎的公用工具, 不能依賴Util以外的其他模塊.[br]
## 2. 主要以直接可呼叫使用為目標, 減少外部使用還需先new建立物件的狀況.
## 

# const =========

## 路徑
var PATH : String

# sub_index =====

## 子索引
var sub_indexes := []

## 隨機
var RNG

## JavaScript
var WebJS


# class =========

## 圖
var Graph
## 實例管理
var InstMgr
## 實例管理節點
var InstMgrNode
## 位元組交換器
var BytesTransfer

# inst ==========

## 數學
var math
## 非同步
var async
## 腳本相關
var gdscript
## 訊號相關
var signals
## 輸入
var input
## 視圖內容
var viewport_content
## 節點
var node
## UI
var ui
## 字典
var dict
## 陣列
var array
## 字串
var string
## AES
var aes
## 獨特ID
var uniq_id
## HTTP
var http
## 設定檔
var config
## 截圖
var screenshot
## 點陣圖
var bmp
## 作業系統行程
var process

# other =========

var _class := {}

# func ==========

## 建立索引
func index (Uzil, _parent_index) :
	self.PATH = _parent_index.PATH.path_join("util")
	
	# 綁定 索引
	UREQ.bind(&"Uzil", &"Util",
		func():
			
			# inner class
			self._class._Async = Uzil.load_script(self.PATH.path_join("async.gd"))
			self._class._GDScript = Uzil.load_script(self.PATH.path_join("gdscript.gd"))
			self._class._Signals = Uzil.load_script(self.PATH.path_join("signals.gd"))
			self._class._Input = Uzil.load_script(self.PATH.path_join("input/input.gd"))
			self._class._Keycode = Uzil.load_script(self.PATH.path_join("input/keycode.gd"))
			self._class._ViewportContent = Uzil.load_script(self.PATH.path_join("viewport_content/viewport_content.gd"))
			self._class._Node = Uzil.load_script(self.PATH.path_join("node.gd"))
			self._class._UI = Uzil.load_script(self.PATH.path_join("ui.gd"))
			self._class._Dictionary = Uzil.load_script(self.PATH.path_join("dictionary.gd"))
			self._class._Array = Uzil.load_script(self.PATH.path_join("array.gd"))
			self._class._AES = Uzil.load_script(self.PATH.path_join("aes.gd"))
			self._class._String = Uzil.load_script(self.PATH.path_join("string.gd"))
			self._class._UniqID = Uzil.load_script(self.PATH.path_join("uniq_id.gd"))
			self._class._Http = Uzil.load_script(self.PATH.path_join("http.gd"))
			self._class._Config = Uzil.load_script(self.PATH.path_join("config.gd"))
			self._class._Screenshot = Uzil.load_script(self.PATH.path_join("screenshot.gd"))
			self._class._BMP = Uzil.load_script(self.PATH.path_join("bmp.gd"))
			self._class._Process = Uzil.load_script(self.PATH.path_join("process.gd"))
			
			# class
			self.Graph = Uzil.load_script(self.PATH.path_join("graph/graph.gd"))
			self.BytesTransfer = Uzil.load_script(self.PATH.path_join("bytes_transfer.gd"))
			self.InstMgr = Uzil.load_script(self.PATH.path_join("inst_mgr.gd"))
			self.InstMgrNode = Uzil.load_script(self.PATH.path_join("inst_mgr_node.gd"))

			self.init(_parent_index)
			return self
	)
	
	# sub index
	self.RNG = Uzil.load_script(self.PATH.path_join("rng/index_rng.gd")).new()
	self.sub_indexes.push_back("RNG")
	
	self.WebJS = Uzil.load_script(self.PATH.path_join("webjs/index_webjs.gd")).new()
	self.sub_indexes.push_back("WebJS")
	
	# 建立索引
	for each in self.sub_indexes :
		self[each].index(Uzil, self)
	
	return self

## 初始化
func init (__parent_index) :
	self.async = self._class._Async.new()
	self.gdscript = self._class._GDScript.new()
	self.signals = self._class._Signals.new()
	self.aes = self._class._AES.new()
	self.string = self._class._String.new()
	self.node = self._class._Node.new()
	self.ui = self._class._UI.new()
	self.dict = self._class._Dictionary.new()
	self.array = self._class._Array.new()
	self.uniq_id = self._class._UniqID.new()
	self.http = self._class._Http.new()
	self.config = self._class._Config.new()
	self.screenshot = self._class._Screenshot.new()
	self.bmp = self._class._BMP.new()
	self.process = self._class._Process.new()
	
	self.viewport_content = self._class._ViewportContent.new()
	self.viewport_content.init(self)
	
	self.input = self._class._Input.new().init(self, {
		"keycode" : self._class._Keycode.new(),
	})
	
	return self
