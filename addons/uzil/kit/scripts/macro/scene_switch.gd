extends Node

# Variable ===================

@export
var is_enabled : bool = false

@export
var is_load_cmdline_arg := true

## 當前場景
var _current_scenes : Array = []
var _current_scenes_node : Dictionary = {}

## 要載入到哪個節點底下
@export
var id_to_parent_node : Dictionary = {}

## 場景 名稱:路徑 表
## 不能直接用PackedScene, 因為這樣會因為資源關連而直接預載. 無法實現一些動態需求.
@export
var id_to_scene_path : Dictionary = {}

# GDScript ===================

func _ready () :
	var default_parent : String = "__default"
	var default_scene : String = "__default"
	
	for id in self.id_to_parent_node:
		self.id_to_parent_node[id] = self.get_node(self.id_to_parent_node[id])
	
	if not self.id_to_parent_node.has(default_parent) :
		self.id_to_parent_node[default_parent] = self.get_tree().root
	
	# 若 執行命令 有 指定讀取場景
	if self.is_load_cmdline_arg :
		for each in OS.get_cmdline_user_args() :
			# 指定場景 名稱
			if each.begins_with("--load_scene=") : 
				var scene_name : String = each.trim_prefix("--load_scene=")
				# 若有在 場景名稱:路徑表中 則 指定讀取路徑
				if self.id_to_scene_path.has(scene_name) :
					default_scene = scene_name
	
	if self.id_to_scene_path.has(default_scene) :
		self.switch_scene.call_deferred(default_parent, default_scene, false)

# Extends ====================

# Interface ==================

# Public =====================

## 取得當前場景
func get_current_scenes () :
	return self._current_scenes.duplicate()

## 切換場景
func switch_scene (parent_id: String, scene_id: String, is_release_other := true) :
	if not self.is_enabled: return null
	if not self.id_to_parent_node.has(parent_id): return null
	if not self.id_to_scene_path.has(scene_id): return null
	
	var parent : Node = self.id_to_parent_node[parent_id]
	var scene_node : Node = null
	if self._current_scenes.has(scene_id) :
		scene_node = self._current_scenes_node[scene_id]
		if scene_node.get_parent() != parent :
			scene_node.reparent(parent)
	else :
		
		var path : String = self.id_to_scene_path[scene_id]
		
		# 讀取 資源
		var res_info = await UREQ.acc(&"Uzil:res").hold(path)
		if res_info == null : return null
		
		var res_scene : PackedScene = res_info.res
		scene_node = res_scene.instantiate()
		
		self._current_scenes.push_back(scene_id)
		self._current_scenes_node[scene_id] = scene_node
		
		# 加入 場景樹
		parent.add_child(scene_node)
		if not scene_node.is_node_ready():
			await scene_node.ready
	# 釋放 當前場景
	if is_release_other :
		for each_id : String in self._current_scenes_node :
			if each_id == scene_id : continue
			var scene : Node = self._current_scenes_node[each_id]
			#G.print("release %s" % [each_id])
			scene.get_parent().remove_child(scene)
			scene.queue_free()
			self._current_scenes_node.erase(each_id)
			self._current_scenes.erase(each_id)
	
	return scene_node

# Private ====================
