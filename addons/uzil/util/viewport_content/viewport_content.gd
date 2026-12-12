
## 視圖內容 ViewportContent
##
## 用來處理viewport的一些實際數據(如滑鼠座標的絕對座標), 或轉換為content的應用數據
## 會由放在SceneTree中的viewport_content_node,
## 來蒐集該viewport_content的資料, 並寫入在可全局取得的對應實例中.
##

## 實例

# Variable ===================

## 路徑
var PATH : String = ""

## 實例管理
var _inst_mgr = null

# GDScript ===================

# Extends ====================

# Interface ==================

# Public =====================

func init (Util) :
	var Uzil = UREQ.acc(&"Uzil:Uzil")
	
	self.PATH = Util.PATH.path_join("viewport_content")
	
	## 建立 實例管理
	self._inst_mgr = Util.InstMgr.new()
	return self

## 註冊 實例
func reg_inst (viewport: Viewport, inst) :
	self._inst_mgr.reg(str(viewport.get_instance_id()), inst)

## 取得 對應視圖 的 已註冊實例
func in_viewport (viewport: Viewport) :
	return self._inst_mgr.inst(str(viewport.get_instance_id()))

# Private ====================
