
var js = null

func _init (_js) :
	self.js = _js

## 初始化
func init () :
	await self.js.eval_file("webjs_fs.js.txt")

## 是否存在
func exists (path: String) :
	var res = await self.js.invoke("fsExist", [path])
	return res if res != null else false

## 讀取
## invoke 的回傳是 JavaScriptObject（ArrayBuffer 或 Uint8Array），整段複製成 PackedByteArray
func read (path: String) :
	var buf = await self.js.invoke("fsRead", [path])
	if buf == null :
		return PackedByteArray()
	return JavaScriptBridge.js_buffer_to_packed_byte_array(buf)

## 寫入
func write (path: String, buffer: PackedByteArray) :
	return await self.js.invoke("fsWrite", [path, Marshalls.raw_to_base64(buffer)])

## 移除
func remove (path: String) :
	return await self.js.invoke("fsRemove", [path])
