var js = null

func _init (_js) :
	self.js = _js

func init () :
	await self.js.eval_file("webjs_webcam.js.txt")

## 開啟攝影機。成功回傳 {width, height}，失敗回傳 null。
## getUserMedia 必須由使用者操作觸發。
func start (width := 1920, height := 1080, facing := "user") :
	var res = await self.js.invoke("webcamStart", [width, height, facing])
	if res == null :
		return null
	return {
		"width": int(res[0]),
		"height": int(res[1]),
	}

func stop () :
	return await self.js.invoke("webcamStop", [])

## 抓取目前畫面。尚未就緒回傳 null，否則 {width, height, bytes}（RGBA8）。
## invoke 的回傳是 JavaScriptObject。第三格是 Uint8Array，整段複製成 PackedByteArray。
func grab () :
	var res = await self.js.invoke("webcamGrab", [])
	if res == null :
		return null
	return {
		"width": int(res[0]),
		"height": int(res[1]),
		"bytes": JavaScriptBridge.js_buffer_to_packed_byte_array(res[2]),
	}
