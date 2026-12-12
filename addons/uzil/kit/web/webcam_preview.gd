extends Node

## 網路攝影機預覽
##
## 透過 WebJS.webcam 抓取 RGBA8 畫面，寫入保留的 ImageTexture，並設定到 TextureRect。
##

# Variable ===================

## 顯示目標
@export
var texrect : TextureRect = null

## 理想寬度
@export
var width : int = 1920

## 理想高度
@export
var height : int = 1080

## 鏡頭方向
## user / environment
@export
var facing : String = "environment"

## 每幀間隔秒數。0 表示每個 process 都更新。
@export
var interval_sec : float = 0.0

## 保留的影像
var image : Image = null

## 保留的貼圖
var texture : ImageTexture = null

var _js = null
var _gen : int = 0
var _running : bool = false
var _previewing : bool = false
var _grabbing : bool = false
var _elapsed : float = 0.0

# GDScript ===================

func _ready () :
	if self.texrect == null :
		var parent = self.get_parent()
		if parent is TextureRect :
			self.texrect = parent

func _exit_tree () :
	self.stop()

func _process (_dt) :
	if not self._previewing : return
	self._elapsed += _dt
	if self.interval_sec > 0.0 and self._elapsed < self.interval_sec : return
	if self._grabbing : return
	self._elapsed = 0.0
	self._grab()

# Public =====================

## 開啟攝影機並持續更新貼圖。需由使用者操作呼叫，瀏覽器才會允許 getUserMedia。
func start () :
	if self._running : return
	if not OS.has_feature("web") :
		G.print("[webcam_preview] not support non-web")
		return
	
	self._running = true
	var gen := self._gen
	
	self._js = await UREQ.accync(&"Uzil:webjs")
	if gen != self._gen or not self.is_inside_tree() :
		self._running = false
		return
	if self._js == null or self._js.webcam == null :
		self._running = false
		return
	
	var started = await self._js.webcam.start(self.width, self.height, self.facing)
	if started == null or gen != self._gen or not self.is_inside_tree() :
		self._running = false
		return
	
	self._elapsed = 0.0
	self._previewing = true

## 停止更新並關閉攝影機
func stop () :
	self._gen += 1
	self._running = false
	self._previewing = false
	self._elapsed = 0.0
	
	if self._js != null and self._js.webcam != null :
		self._js.webcam.stop()

# Private ====================

func _grab () :
	self._grabbing = true
	var gen := self._gen
	var frame = await self._js.webcam.grab()
	self._grabbing = false
	if gen != self._gen or not self.is_inside_tree() : return
	if frame != null :
		self._apply_frame(frame)

func _apply_frame (frame: Dictionary) :
	var w := int(frame.width)
	var h := int(frame.height)
	var bytes : PackedByteArray = frame.bytes
	if self.image == null or self.image.get_width() != w or self.image.get_height() != h :
		self.image = Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, bytes)
		if self.texture == null :
			self.texture = ImageTexture.create_from_image(self.image)
		else :
			self.texture.set_image(self.image)
	else :
		self.image.set_data(w, h, false, Image.FORMAT_RGBA8, bytes)
		self.texture.update(self.image)
	if self.texrect != null :
		self.texrect.texture = self.texture
