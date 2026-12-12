
var gdbridge : JavaScriptObject

var fs = null

var webcam = null

var _js_callbacks : Dictionary = {}

var _msg_to_listeners : Dictionary = {}

## 初始化
func init () :
	if not OS.has_feature("web") : return
	
	var WebJS = UREQ.acc(&"Uzil:Util.WebJS")
	
	await self.eval_file("gdbridge.js.txt")
	self.gdbridge = JavaScriptBridge.get_interface("gdbridge")
	
	self.fs = WebJS.FS.new(self)
	self.webcam = WebJS.Webcam.new(self)
	await self.fs.init()
	await self.webcam.init()

## 執行模組腳本
func eval_file (file_name: String) :
	var WebJS = UREQ.acc(&"Uzil:Util.WebJS")
	var res = UREQ.acc(&"Uzil:res")
	var res_info = await res.hold(WebJS.PATH.path_join(file_name))
	if res_info != null :
		JavaScriptBridge.eval(res_info.res.text, true)

## 偵錯印出
func log (msg) :
	if self.gdbridge != null :
		self.gdbridge.log(str(msg))


## 
# 呼叫
# ret_cb 第一個參數是錯誤訊息，第二個是結果
##
func invoke (msg: String, args := []) :
	var ref : Dictionary = {
		"ret_cb": null,
		"res": null,
	}
	
	var jargs = JavaScriptBridge.create_object("Array", args.size())
	for idx in args.size() :
		jargs[idx] = args[idx]
	
	var signal_ctrlr = UREQ.acc(&"Uzil:Util").async.signal_waiter()
	var ret_cb : JavaScriptObject = JavaScriptBridge.create_callback(func(cb_args):
		var err = cb_args[0] if cb_args.size() > 0 else null
		if err != null :
			push_error("[WebJS] invoke %s: %s" % [msg, str(err)])
		elif cb_args.size() > 1 :
			ref["res"] = cb_args[1]
		self._js_callbacks.erase(ref["ret_cb"])
		signal_ctrlr.emit()
	)
	self._js_callbacks[ret_cb] = true
	ref["ret_cb"] = ret_cb
	
	self.gdbridge.invoke(msg, jargs, ret_cb)
	
	await signal_ctrlr.until_emit()
	
	var res = ref["res"]
	ref.clear()
	
	return res

## 
# 註冊 偵聽
# 同一 msg 只向 JS 註冊一個介面 callback，其餘聽者留在 GDScript
##
func on (msg: String, id: String, cb: Callable) :
	var listeners : Dictionary = {}
	if not self._msg_to_listeners.has(msg) :
		listeners[id] = cb
		self._msg_to_listeners[msg] = listeners
	else :
		listeners = self._msg_to_listeners[msg]
		listeners[id] = cb

	# 如果已經有該msg與js的callback，則直接返回
	if self._js_callbacks.has(msg) : return
	# 綁定msg與js的callback
	await self._bind_msg(msg)

## 
# 取消 偵聽
# 最後一個聽者離開後才向 JS 解除
##
func off (msg: String, id: String) :
	# 如果沒有該msg存在，則直接返回
	if not self._msg_to_listeners.has(msg) : return
	# 如果該msg存在，則移除該id的listener
	self._msg_to_listeners[msg].erase(id)
	# 如果該msg還有listener，則直接返回
	if not self._msg_to_listeners[msg].is_empty() : return
	# 如果該msg沒有listener，則移除該msg
	self._msg_to_listeners.erase(msg)
	
	# 如果已經沒有該msg的callback，則直接返回
	if not self._js_callbacks.has(msg) : return
	await self._await_bridge(func(resolve):
		self.gdbridge.off(msg, resolve)
	)
	self._js_callbacks.erase(msg)

func _bind_msg (msg: String) :
	if self._js_callbacks.has(msg) :
		return
	var msg_key := msg
	var iface_cb : JavaScriptObject = JavaScriptBridge.create_callback(func(args):
		self._dispatch_msg(msg_key, args)
	)
	self._js_callbacks[msg] = iface_cb
	await self._await_bridge(func(resolve):
		self.gdbridge.on(msg_key, iface_cb, resolve)
	)

func _dispatch_msg (msg: String, args) :
	var bucket : Dictionary = self._msg_to_listeners.get(msg, {})
	for each_id in bucket.keys() :
		if not bucket.has(each_id) : continue
		var listener : Callable = bucket[each_id]
		if listener.is_valid() :
			listener.call(args)

## 類似 Promise 的機制，等待 JS 回傳結果。
func _await_bridge (call_js: Callable) :
	var ref : Dictionary = {
		"resolve_cb": null,
	}
	var signal_ctrlr = UREQ.acc(&"Uzil:Util").async.signal_waiter()
	var resolve_cb : JavaScriptObject = JavaScriptBridge.create_callback(func(_ret):
		self._js_callbacks.erase(ref["resolve_cb"])
		signal_ctrlr.emit()
	)
	self._js_callbacks[resolve_cb] = true
	ref["resolve_cb"] = resolve_cb
	call_js.call(resolve_cb)
	await signal_ctrlr.until_emit()
