@tool
extends Node

## 九宮格貼圖按鈕 點擊遮罩同步
##
## 讀取 NinePatchRect.texture, 依該節點的邊界, region, draw_center 與軸向拉伸,
## 以貼圖按鈕目前尺寸點陣化後設為 TextureButton.texture_click_mask.
## 不改寫 NinePatchRect 的貼圖.
##

# Variable ===================

## 是否啟用
@export
var is_enabled : bool = true

## 目標 九宮格
@export
var nine_patch : NinePatchRect = null :
	set (value) :
		nine_patch = value
		if Engine.is_editor_hint() : return
		self.refresh()

## 目標 貼圖按鈕
@export
var texture_button : TextureButton = null :
	set (value) :
		var last : TextureButton = texture_button
		texture_button = value
		if Engine.is_editor_hint() : return
		self._bind_button(last, texture_button)
		self.refresh()

## 閥值
@export
var threshold : float = 0.1 :
	set (value) :
		threshold = value
		if Engine.is_editor_hint() : return
		self.refresh()

var _cached_tex : Texture2D = null
var _cached_image : Image = null
var _last_key : String = ""

var _src_pos : float = 0.0
var _center_sub : int = 0

# GDScript ===================

func _ready () :
	if Engine.is_editor_hint() : return
	self._bind_button(null, self.texture_button)
	self.refresh()

func _process (_dt : float) :
	if Engine.is_editor_hint() : return
	if not self.is_enabled : return
	var key := self._layout_key()
	if key == self._last_key : return
	self.refresh()

# Extends ====================

# Interface ==================

# Public =====================

func refresh () :
	if not self.is_enabled : return
	self._last_key = self._layout_key()
	if self.texture_button == null or self.nine_patch == null : return

	var tex := self.nine_patch.texture
	var size := self.texture_button.size
	var dest_w := int(ceil(size.x))
	var dest_h := int(ceil(size.y))
	if dest_w < 1 or dest_h < 1 : return
	if tex == null :
		self.texture_button.texture_click_mask = null
		return

	var bitmap := self._build_mask(tex, dest_w, dest_h)
	self.texture_button.texture_click_mask = bitmap

# Private ====================

func _bind_button (last : TextureButton, cur : TextureButton) -> void :
	if last != null and last.resized.is_connected(self.refresh) :
		last.resized.disconnect(self.refresh)
	if cur != null and not cur.resized.is_connected(self.refresh) :
		cur.resized.connect(self.refresh)

func _layout_key () -> String :
	if self.nine_patch == null or self.texture_button == null :
		return ""
	var np := self.nine_patch
	return "%s|%s|%s|%s|%s|%s|%s|%s|%s|%s" % [
		self.texture_button.size,
		np.patch_margin_left,
		np.patch_margin_top,
		np.patch_margin_right,
		np.patch_margin_bottom,
		np.axis_stretch_horizontal,
		np.axis_stretch_vertical,
		np.region_rect,
		np.draw_center,
		np.texture,
	]

func _image_of (tex : Texture2D) -> Image :
	if self._cached_tex == tex and self._cached_image != null :
		return self._cached_image
	self._cached_tex = tex
	var img := tex.get_image()
	if img != null and img.get_format() != Image.FORMAT_RGBA8 :
		img = img.duplicate()
		img.convert(Image.FORMAT_RGBA8)
	self._cached_image = img
	return img

## 對應 Godot canvas nine-patch 的 map_ninepatch_axis.
## 回傳來源區域內的像素位置, 並以 _center_sub 記錄是否經過中心帶.
func _map_axis (pixel : float, draw_size : float, tex_size : float, margin_begin : float, margin_end : float, mode : int) -> void :
	self._center_sub = 0
	if pixel < margin_begin :
		self._src_pos = pixel
		return
	if pixel >= draw_size - margin_end :
		self._src_pos = tex_size - (draw_size - pixel)
		return

	if not self.nine_patch.draw_center :
		self._center_sub = 1

	var src_mid := tex_size - margin_begin - margin_end
	var dst_mid := draw_size - margin_begin - margin_end
	if mode == NinePatchRect.AXIS_STRETCH_MODE_TILE :
		if src_mid <= 0.0 :
			self._src_pos = margin_begin
			return
		self._src_pos = margin_begin + fposmod(pixel - margin_begin, src_mid)
		return
	if mode == NinePatchRect.AXIS_STRETCH_MODE_TILE_FIT :
		if dst_mid <= 0.0 :
			self._src_pos = margin_begin
			return
		var scale := maxf(1.0, floor(dst_mid / maxf(src_mid, 0.0000001) + 0.5))
		var ratio := fposmod((pixel - margin_begin) / dst_mid * scale, 1.0)
		self._src_pos = margin_begin + ratio * src_mid
		return
	if dst_mid <= 0.0 :
		self._src_pos = margin_begin
		return
	var stretch_ratio := (pixel - margin_begin) / dst_mid
	self._src_pos = margin_begin + stretch_ratio * src_mid

func _build_mask (tex : Texture2D, dest_w : int, dest_h : int) -> BitMap :
	var src := self._image_of(tex)
	var bitmap := BitMap.new()
	if src == null :
		return bitmap

	var region := self.nine_patch.region_rect
	if region.size.x <= 0.0 or region.size.y <= 0.0 :
		region = Rect2(0, 0, src.get_width(), src.get_height())

	var ml := float(self.nine_patch.patch_margin_left)
	var mt := float(self.nine_patch.patch_margin_top)
	var mr := float(self.nine_patch.patch_margin_right)
	var mb := float(self.nine_patch.patch_margin_bottom)
	var axis_h : int = self.nine_patch.axis_stretch_horizontal
	var axis_v : int = self.nine_patch.axis_stretch_vertical
	var src_w := src.get_width()
	var src_h := src.get_height()
	if src_w < 1 or src_h < 1 :
		return bitmap
	var src_bytes := src.get_data()
	var draw_w := float(dest_w)
	var draw_h := float(dest_h)
	var region_x := region.position.x
	var region_y := region.position.y

	var bytes := PackedByteArray()
	bytes.resize(dest_w * dest_h * 4)
	var i := 0
	for y in dest_h :
		var py := float(y) + 0.5
		for x in dest_w :
			var px := float(x) + 0.5
			self._map_axis(px, draw_w, region.size.x, ml, mr, axis_h)
			var sx := self._src_pos
			var sub := self._center_sub
			self._map_axis(py, draw_h, region.size.y, mt, mb, axis_v)
			var sy := self._src_pos
			sub += self._center_sub

			var alpha := 0
			if sub < 2 :
				var ix := clampi(int(floor(region_x + sx)), 0, src_w - 1)
				var iy := clampi(int(floor(region_y + sy)), 0, src_h - 1)
				var idx := (iy * src_w + ix) * 4 + 3
				if idx >= 0 and idx < src_bytes.size() :
					alpha = src_bytes[idx]
			bytes[i] = 255
			bytes[i + 1] = 255
			bytes[i + 2] = 255
			bytes[i + 3] = alpha
			i += 4

	var image := Image.create_from_data(dest_w, dest_h, false, Image.FORMAT_RGBA8, bytes)
	bitmap.create_from_image_alpha(image, self.threshold)
	return bitmap
