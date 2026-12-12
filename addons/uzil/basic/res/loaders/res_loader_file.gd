
## Uzil.Basic.Res.Loader.File 檔案讀取器
##
## 以 FileAccess 讀取檔案位元組, 並轉為常見執行期資源 (jpg/png/ogg).
## 文字檔仍由內建讀取器處理.
##

# Variable ===================

## 資源
var Res = null

## 資源管理實體
var res_inst = null

## 完整路徑 對 資源資訊
var full_path_to_res_info := {}

## 是否偵錯
var is_debug := false

# GDScript ===================

func _init (res_inst) :
	self.Res = UREQ.acc(&"Uzil:Basic.Res")
	
	self.res_inst = res_inst

# Extends ====================

# Interface ==================

## 是否處理 此路徑
## file:// 且格式為 png / jpg / jpeg / ogg. 格式取 type_hint, 否則取副檔名.
func res_can_handle (full_path: String, options = null) -> bool :
	if not full_path.begins_with("file://") :
		return false
	var format := self._request_format(full_path, options)
	return format == "png" or format == "jpg" or format == "ogg"

## 檢查 資源是否存在
func res_exist (full_path: String, options = null) :
	return self.full_path_to_res_info.has(full_path)

## 取得 資源
func res_get (full_path: String, options = null) :
	return self.full_path_to_res_info[full_path]

## 讀取 資源
func res_load (full_path: String, options = null) :
	
	var res_info = null
	
	# 讀取
	var res = self.load_by_path(full_path, options)
	
	# 若 資源 存在
	if res != null :
		# 建立 資源資訊
		res_info = self.Res.Info.new(res)
		# 註冊 當釋放時 向 此讀取器 更新
		res_info.on_drop.push_back(func():
			self._update_res_info(res_info)
		)
		# 設置 完整路徑 (之後查找用)
		res_info.data.full_path = full_path
		
		if self.is_debug :
			G.print("[Res.Loader.File] res_load : full_path[%s]" % [full_path])
			
		# 紀錄
		self.full_path_to_res_info[full_path] = res_info
	
	
	return res_info

## 釋放
func res_drop (res_info, holder) :
	# 若 指定 資源
	if res_info != null :
		# 若 指定 持有者 則 釋放 該持有者
		if holder != null :
			return res_info.drop(holder)
		# 若 無指定 持有者 則 釋放 所有持有者
		else :
			return res_info.drop_all()
	# 若 無指定 資源
	else :
		# 若 指定 持有者 則 對 所有資源 釋放 該持有者
		if holder != null :
			for each in self.full_path_to_res_info.values() :
				each.drop(holder)
		# 若 無指定 持有者 則 對 所有資源 釋放 所有持有者
		else :
			for each in self.full_path_to_res_info.values() :
				each.drop_all()

# Public =====================

## 讀取 資源 透過路徑
func load_by_path (full_path: String, options = null) :
	
	# 類型提示
	var type_hint := ""
	
	# 選項
	if options != null :
		if options.has("type_hint") :
			type_hint = str(options["type_hint"]).to_lower()
	
	# 試取得 檔案路徑
	var file_path = self.res_inst.get_file_path_if_is(full_path)
	
	if self.is_debug :
		G.print("[Res.Loader.File] load_by_path : full_path[%s] type_hint[%s]" % [full_path, type_hint])
	
	# 若 檔案路徑 存在
	if file_path != null :
		full_path = file_path
	
	if not FileAccess.file_exists(full_path) :
		push_error("[Res.Loader.File] file not exist : %s" % [full_path])
		return null
	
	# 格式 由 type_hint 或 副檔名
	var format := self._request_format(full_path, options)
	
	var bytes : PackedByteArray = FileAccess.get_file_as_bytes(full_path)
	var res = self._bytes_to_res(format, bytes, full_path)
	
	if self.is_debug :
		G.print("[Res.Loader.File] load_by_path loaded res : %s" % res)
	
	return res

# Private ====================

## 請求格式. type_hint 優先, 否則副檔名. jpeg 視為 jpg.
func _request_format (full_path: String, options = null) -> String :
	var format := ""
	if options != null and options.has("type_hint") :
		format = str(options["type_hint"]).to_lower()
	if format.is_empty() :
		format = full_path.get_extension().to_lower()
	if format == "jpeg" :
		format = "jpg"
	return format

## 位元組 轉 資源
func _bytes_to_res (format: String, bytes: PackedByteArray, full_path: String) :
	match format :
		"png" :
			var image := Image.new()
			var err := image.load_png_from_buffer(bytes)
			if err != OK :
				push_error("[Res.Loader.File] load png failed : %s err[%s]" % [full_path, err])
				return null
			return ImageTexture.create_from_image(image)
		"jpg" :
			var image := Image.new()
			var err := image.load_jpg_from_buffer(bytes)
			if err != OK :
				push_error("[Res.Loader.File] load jpg failed : %s err[%s]" % [full_path, err])
				return null
			return ImageTexture.create_from_image(image)
		"ogg" :
			var stream := AudioStreamOggVorbis.load_from_buffer(bytes)
			if stream == null :
				push_error("[Res.Loader.File] load ogg failed : %s" % [full_path])
				return null
			return stream
		_ :
			push_error("[Res.Loader.File] unsupported format[%s] : %s" % [format, full_path])
			return null

## 更新 資源資訊
func _update_res_info (res_info) :
	# 若 非存活 則
	if not res_info.is_alive() :
		# 移除 註冊
		self.full_path_to_res_info.erase(res_info.data.full_path)
