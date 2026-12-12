extends RefCounted

## 位元組傳輸器
## 
## 用來持續接收Bytes片段, 持續判斷是否傳輸完畢並發送事件
##

class TransSession:
	## 識別
	var id : int = -1
	## 總傳輸大小
	var total_size : int = 0
	## 片段數量
	var seqs_count : int = 0
	## 片段列表
	var chunks : Dictionary = {}
	## 結果
	var result : PackedByteArray
	## 是否結束
	var is_done : bool = false
	## 初始化
	func _init (id: int, total_size: int, seqs_count: int):
		self.id = id
		self.total_size = total_size
		self.seqs_count = seqs_count

# Variable ===================

## 當一個傳輸任務完全接收完畢時發出
signal data_received (session: TransSession, res_data: PackedByteArray)

## 儲存進行中的傳輸任務
## 結構: { id: { "total_size": int, "buffer": PackedByteArray } }
var _sessions := {}

# Extends ====================

# Interface ==================

# Public =====================

## 讀取 BinaryDict，將 PackedByteArray 解析為 Dictionary
## key_to_hint: { "key_name": "hint_type" }
## hint_type: "int", "float", "str", "bool", "json", "bytes"
func load_bdict (packet: PackedByteArray, key_to_hint: Dictionary) -> Dictionary:
	#var start_time : int = Time.get_ticks_msec()
	
	var result := {}
	var buffer := StreamPeerBuffer.new()
	buffer.data_array = packet
	
	if packet.size() < 4:
		return result
	
	# 資料總數
	var count = buffer.get_u32()
	# 每個資料
	for idx in range(count):
		if buffer.get_available_bytes() < 4: break
		
		# 讀取 Key
		var key_len = buffer.get_u32()
		if buffer.get_available_bytes() < key_len: break
		var key = buffer.get_data(key_len)[1].get_string_from_utf8()
		
		# 讀取 Value
		if buffer.get_available_bytes() < 8: break
		var val_len = buffer.get_u64()
		if buffer.get_available_bytes() < val_len: break
		var val_bytes = buffer.get_data(val_len)[1]
		
		# 根據 Hint 轉換型別
		var hint = key_to_hint.get(key, "bytes")
		
		match hint:
			"int":
				result[key] = val_bytes.decode_s64(0)
			"float":
				result[key] = val_bytes.decode_double(0)
			"bool":
				result[key] = val_bytes.decode_s8(0) > 0
			"str", "string":
				result[key] = val_bytes.get_string_from_utf8()
			"json", "dict", "list":
				var json_str = val_bytes.get_string_from_utf8()
				result[key] = JSON.parse_string(json_str)
			"bytes":
				result[key] = val_bytes
			_:
				result[key] = val_bytes
	
	#print("load_bdict costtime : %s" % [start_time - Time.get_ticks_msec()])
	return result

## 被動接收字節資料並進行解析
func receive_bytes (packet: PackedByteArray):
	if packet.size() < 1:
		return null
	
	var frame_type = packet[0]
	var payload = packet.slice(1)
	
	var session = null
	
	match frame_type:
		0x01: # Start Frame
			session = self._handle_start(payload)
		0x02: # Data Frame
			session = self._handle_data(payload)
		0x03: # End Frame
			session = self._handle_end(payload)
	
	return session

# Private ====================

## 處理開始封包
## [ID(4 bytes)][TotalSize(8 bytes)][SeqsCount(4 bytes)]
func _handle_start (payload: PackedByteArray) :
	if payload.size() < 16: return null
	
	var trans_id := payload.decode_u32(0)
	var total_size := payload.decode_u64(4)
	var seqs_count := payload.decode_u32(12)
	
	if self._sessions.has(trans_id):
		push_warning("Transmission ID collision for ID %d. Overwriting session." % trans_id)
	
	var session : TransSession = TransSession.new(trans_id, total_size, seqs_count)
	#session.starttime = Time.get_ticks_msec()
	self._sessions[trans_id] = session
	
	return session

## 處理數據封包
## [ID(4 bytes)][SEQ(4 bytes)][Payload]
func _handle_data (payload: PackedByteArray) :
	if payload.size() < 8: return null
	
	var trans_id := payload.decode_u32(0)
	var seq := payload.decode_u32(4)
	var chunk := payload.slice(8)
	
	if not self._sessions.has(trans_id): return null
	
	var session = self._sessions[trans_id]
	session.chunks[seq] = chunk
	
	# 檢查是否已收到所有分段
	if session.chunks.size() == session.seqs_count:
		self._finish_trans(trans_id)
		#print("finished session costtime: %s" % [Time.get_ticks_msec() - session.starttime])
	
	return session

## 處理結束封包
## [ID(4 bytes)]
func _handle_end (payload: PackedByteArray) :
	if payload.size() < 4: return null
	
	var trans_id := payload.decode_u32(0)
	
	if not self._sessions.has(trans_id): return null
	
	var session = self._sessions[trans_id]
	self._finish_trans(trans_id)
	
	return session

## 完成傳輸
func _finish_trans(trans_id: int) :
	var session : TransSession = self._sessions[trans_id]
	var final_data = PackedByteArray()
	
	var chunks : Dictionary = session.chunks
	
	# 根據序號排序並組合成最終資料
	var seqs = chunks.keys()
	seqs.sort()
	for s in seqs:
		final_data.append_array(chunks[s])
	#print("size: %s" % [final_data.size()])
	# 設置結果
	session.result = final_data
	# 發出完成訊號
	self.data_received.emit(session, final_data)
	# 釋放該次傳輸的暫存資料
	self._sessions.erase(trans_id)
	
	return session
