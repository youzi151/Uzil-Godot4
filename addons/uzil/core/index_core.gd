# desc ==========

## 索引 Core 核心
##
## 底層核心功能類型, 受其他上層功能類型所使用.
##

# const ========

## 路徑
var PATH : String

# sub_index =====

## 子索引
var sub_indexes := []

## 呼叫器
var Invoker
## 事件
var Evt
## 行動佇列
var TaskQueue
## 時間
var Times
## 物件池
var ObjPool
## 變數庫
var Vars
## 競標數值
var BidVal
## 總結數值
var SumVal

# inst ==========

# other =========

# func ==========

## 建立索引
func index (Uzil, _parent_index) :
	self.PATH = _parent_index.PATH.path_join("core")
	
	# class
	self.BidVal = Uzil.load_script(self.PATH.path_join("bid_val/bid_val.gd"))
		
	# 綁定 索引 競標變數
	UREQ.bind(&"Uzil", &"Core.BidVal", self.BidVal, {
		"alias" : ["BidVal"]
	})
	
	# sub index
	self.Times = Uzil.load_script(self.PATH.path_join("times/index_times.gd")).new()
	self.sub_indexes.push_back(self.Times)
	
	self.Invoker = Uzil.load_script(self.PATH.path_join("invoker/index_invoker.gd")).new()
	self.sub_indexes.push_back(self.Invoker)
	
	self.Evt = Uzil.load_script(self.PATH.path_join("evt/index_evt.gd")).new()
	self.sub_indexes.push_back(self.Evt)
	
	self.TaskQueue = Uzil.load_script(self.PATH.path_join("task_queue/index_task_queue.gd")).new()
	self.sub_indexes.push_back(self.TaskQueue)
	
	self.ObjPool = Uzil.load_script(self.PATH.path_join("obj_pool/index_obj_pool.gd")).new()
	self.sub_indexes.push_back(self.ObjPool)
	
	self.Vars = Uzil.load_script(self.PATH.path_join("vars/index_vars.gd")).new()
	self.sub_indexes.push_back(self.Vars)
	
	self.SumVal = Uzil.load_script(self.PATH.path_join("sum_val/index_sum_val.gd")).new()
	self.sub_indexes.push_back(self.SumVal)
	
	# 建立索引
	for each in self.sub_indexes :
		each.index(Uzil, self)
	
	return self
