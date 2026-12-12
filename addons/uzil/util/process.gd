## Process 作業系統行程
##
## 以系統殼層執行字串指令, 將 PID 記在記憶體並寫入與執行檔同層的 `{name}.pid`.
##

# Variable ===================

## name -> pid
var _pids := {}
## pid -> name
var _names := {}
## 隨 Godot 結束而關閉的 pid
var _sub_proc_pids := {}
## 關閉前要執行的
var before_quit : Array[Callable] = []

# Interface ==================

func _init () :
	Engine.get_main_loop().root.close_requested.connect(self._before_quit)

# Public =====================

## 關閉主程式
func quit (exit_code = 0) :
	await self._before_quit()
	Engine.get_main_loop().quit(exit_code)


## 是否支援 (Windows / Linux / macOS)
func is_supported () -> bool :
	match OS.get_name() :
		"Windows", "Linux", "macOS", "FreeBSD", "NetBSD", "OpenBSD" :
			return true
		_ :
			return false


## PID 檔所在目錄 (編輯器為專案根, 匯出為 exe 目錄)
func get_pid_dir () -> String :
	var dir : String = G.get_current_file_path()
	if dir.is_empty() :
		dir = OS.get_executable_path().get_base_dir()
	return dir


## PID 檔路徑
func get_pid_path (process_name: String) -> String :
	if not self._is_name_ok(process_name) :
		return ""
	return self.get_pid_dir().path_join("%s.pid" % [process_name])


## 取得 pid, 從記憶體 或 檔案 無則 -1
func get_pid (process_name: String) -> int :
	var pid : int = self._pids.get(process_name, -1)
	if pid < 0 :
		pid = self._read_pid_file(process_name)
	return pid


## 記憶體中的名稱, 無則空字串
func get_name (pid: int) -> String :
	return self._names.get(pid, "")


## 行程是否仍在跑
func is_running (pid: int) -> bool :
	if pid < 0 :
		return false
	return OS.is_process_running(pid)


## 建立並執行殼層指令字串
## is_sub_proc 為 true 時, 隨 Godot 結束關閉該行程
func create (process_name: String, script: String, is_sub_proc := true, is_open_console := true) -> int :
	if not self._is_name_ok(process_name) :
		return -1
	if not self.is_supported() :
		return -1
	
	var exe := ""
	var args : PackedStringArray = PackedStringArray()
	
	if OS.get_name() == "Windows" :
		exe = OS.get_environment("COMSPEC")
		if exe.is_empty() :
			exe = "cmd.exe"
		args = PackedStringArray(["/C", script])
	else :
		exe = "/bin/sh"
		args = PackedStringArray(["-c", script])
	
	var pid : int = OS.create_process(exe, args, is_open_console)
	if pid < 0 :
		return -1
	
	self._bind(process_name, pid)
	self._write_pid_file(process_name, pid)
	if is_sub_proc :
		self._sub_proc_pids[pid] = true
		self._ensure_quit_hook()
	else :
		self._sub_proc_pids.erase(pid)
	return pid


## 以 pid 結束行程並刪除對應 pid 檔
func close (pid: int) -> Error :
	if pid < 0 :
		return ERR_INVALID_PARAMETER
	
	var process_name : String = self.get_name(pid)
	self._kill_pid(pid)
	
	if process_name.is_empty() :
		process_name = self._find_name_in_files(pid)
	
	if not process_name.is_empty() :
		self._forget_name(process_name)
	else :
		self._sub_proc_pids.erase(pid)
	
	return OK


## 以名稱結束 (記憶體或 pid 檔)
func close_name (process_name: String) -> Error :
	if not self._is_name_ok(process_name) :
		return ERR_INVALID_PARAMETER
	
	var pid : int = self.get_pid(process_name)
	if pid < 0 :
		pid = self._read_pid_file(process_name)
	if pid < 0 :
		self._forget_name(process_name)
		return ERR_DOES_NOT_EXIST
	
	return self.close(pid)

# Private ====================

func _before_quit () :
	for each in self.before_quit :
		if each is Callable :
			await each.call()


func _ensure_quit_hook () -> void :
	if not self.before_quit.has(self._close_sub_procs) :
		self.before_quit.push_back(self._close_sub_procs)


func _close_sub_procs () -> void :
	var pids : Array = self._sub_proc_pids.keys()
	for pid in pids :
		self.close(pid)


func _bind (process_name: String, pid: int) -> void :
	var old_pid : int = self._pids.get(process_name, -1)
	if old_pid >= 0 :
		self._names.erase(old_pid)
	var old_name : String = self._names.get(pid, "")
	if not old_name.is_empty() and old_name != process_name :
		self._pids.erase(old_name)
	self._pids[process_name] = pid
	self._names[pid] = process_name


func _forget_name (process_name: String) -> void :
	var pid : int = self._pids.get(process_name, -1)
	if pid >= 0 :
		self._names.erase(pid)
		self._sub_proc_pids.erase(pid)
	self._pids.erase(process_name)
	self._remove_pid_file(process_name)


func _is_name_ok (process_name: String) -> bool :
	if process_name.is_empty() :
		return false
	if process_name.contains("..") :
		return false
	for ch in ["/", "\\", ":", "*", "?", "\"", "<", ">", "|"] :
		if process_name.contains(ch) :
			return false
	return true


func _kill_pid (pid: int) -> void :
	if OS.get_name() == "Windows" :
		OS.execute("taskkill", PackedStringArray(["/PID", str(pid), "/T", "/F"]))
	else :
		OS.kill(pid)


func _write_pid_file (process_name: String, pid: int) -> bool :
	var path := self.get_pid_path(process_name)
	if path.is_empty() :
		return false
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null :
		return false
	file.store_string(str(pid))
	return true


func _read_pid_file (process_name: String) -> int :
	var path := self.get_pid_path(process_name)
	if path.is_empty() or not FileAccess.file_exists(path) :
		return -1
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null :
		return -1
	var text := file.get_as_text().strip_edges()
	if not text.is_valid_int() :
		return -1
	return text.to_int()


func _remove_pid_file (process_name: String) -> void :
	var path := self.get_pid_path(process_name)
	if path.is_empty() :
		return
	if FileAccess.file_exists(path) :
		DirAccess.remove_absolute(path)


func _find_name_in_files (pid: int) -> String :
	var dir_path := self.get_pid_dir()
	var da := DirAccess.open(dir_path)
	if da == null :
		return ""
	da.list_dir_begin()
	var fname := da.get_next()
	while not fname.is_empty() :
		if not da.current_is_dir() and fname.ends_with(".pid") :
			var process_name := fname.trim_suffix(".pid")
			if self._read_pid_file(process_name) == pid :
				da.list_dir_end()
				return process_name
		fname = da.get_next()
	da.list_dir_end()
	return ""
