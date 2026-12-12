@tool
extends Node

# 變數宣告 ===================

@export
var update_trigger := false

@export
var target : TextureButton

## 父節點原本的基底圖片
@export var base_texture: Texture2D:
	set(value):
		base_texture = value
		if not Engine.is_editor_hint() :
			update_mask()

## 要當作遮罩（挖洞）的所有 Control 節點
@export
var default_controls : Array = []

var _id_to_cache : Dictionary = {}

@export
var click_threshold := 0.1


# 生命週期 ===================

func _ready() -> void:
	if not Engine.is_editor_hint() :
		self.update_mask()
	
	if self.default_controls.size() > 0 :
		self.load_mask("", self.default_controls)

func _process(_delta: float) -> void:
	if Engine.is_editor_hint() and self.update_trigger:
		self.update_trigger = false
		self.update_mask()


# 核心邏輯 ===================

## 依據基底圖片像素與百分比，精準對應多個 Control 遮罩進行 Alpha 相減
func update_mask (cache_id := "", child_controls = null, is_force_reload := false) -> void :
	if not self.target or not self.base_texture: return
	var dict : Dictionary = self.load_mask(cache_id, child_controls, is_force_reload)
	self.target.texture_normal = dict.get("texture")
	self.target.texture_click_mask = dict.get("bitmap")

func load_mask (cache_id := "", child_controls = null, is_force_reload := false) :
	
	if not is_force_reload and self._id_to_cache.has(cache_id) :
		return self._id_to_cache[cache_id]
	
	if child_controls == null :
		child_controls = self.default_controls
	
	# 1. 複製並解壓基底圖片
	var result_image: Image = self.base_texture.get_image().duplicate()
	result_image.decompress()
	
	var img_width := result_image.get_width()
	var img_height := result_image.get_height()
	
	# 取得目標 TextureRect 在畫面上的全域矩形範圍
	var target_rect := target.get_global_rect()
	if target_rect.size.x <= 0 or target_rect.size.y <= 0:
		return
	
	# 2. 先把有效遮罩的資料快取起來（避免在迴圈內重複抓取 Rect 與 Image）
	var mask_data: Array[Dictionary] = []
	for ctrl in child_controls:
		if not is_instance_valid(ctrl) or not ctrl.is_visible_in_tree():
			continue
		
		var c_rect : Rect2 = ctrl.get_global_rect()
		if c_rect.size.x <= 0 or c_rect.size.y <= 0:
			continue
			
		var m_img: Image = null
		if ctrl is TextureRect and ctrl.texture:
			m_img = ctrl.texture.get_image()
			if m_img:
				m_img.decompress()
		
		mask_data.append({
			"rect": c_rect,
			"image": m_img,
			"modulate": ctrl.modulate if "modulate" in ctrl else Color.WHITE
		})
	
	# 3. 以基底圖片的每一個像素為起點進行遍歷
	for y in range(img_height):
		var v := float(y) / float(img_height)
		var global_y := target_rect.position.y + v * target_rect.size.y
		
		for x in range(img_width):
			var u := float(x) / float(img_width)
			var global_x := target_rect.position.x + u * target_rect.size.x
			var global_pos := Vector2(global_x, global_y)
			
			var current_color := result_image.get_pixel(x, y)
			var total_subtract_alpha := 0.0
			
			# 4. 檢查這個像素點落在了哪些遮罩 Control 裡面
			for data in mask_data:
				var c_rect: Rect2 = data["rect"]
				
				if c_rect.has_point(global_pos):
					# 計算該像素在遮罩 Control 內的內部百分比 (0.0 ~ 1.0)
					var local_u := (global_pos.x - c_rect.position.x) / c_rect.size.x
					var local_v := (global_pos.y - c_rect.position.y) / c_rect.size.y
					
					var sub_alpha := 1.0 # 若 Control 沒有貼圖，預設完全扣除
					var m_img: Image = data["image"]
					
					if m_img:
						# 將百分比對應到遮罩貼圖的實際像素座標
						var mx := int(clamp(local_u * m_img.get_width(), 0, m_img.get_width() - 1))
						var my := int(clamp(local_v * m_img.get_height(), 0, m_img.get_height() - 1))
						sub_alpha = m_img.get_pixel(mx, my).a
					
					# 乘以 Control 自身的透明度（Modulate Alpha）
					var mod: Color = data["modulate"]
					sub_alpha *= mod.a
					
					# 累積或取最大扣除量
					total_subtract_alpha = max(total_subtract_alpha, sub_alpha)
			
			# 5. 執行 Alpha 相減
			if total_subtract_alpha > 0.0:
				current_color.a = clampf(current_color.a - total_subtract_alpha, 0.0, 1.0)
				result_image.set_pixel(x, y, current_color)
			
	# 6. 更新或建立 ImageTexture 賦值給父節點
	var texture := ImageTexture.create_from_image(result_image)
	var bitmap := BitMap.new()
	bitmap.create_from_image_alpha(result_image, self.click_threshold)
	
	var result := {
		"texture": texture,
		"bitmap": bitmap
	}
	
	self._id_to_cache[cache_id] = result
	
	return result
