extends Node

# Variable ===================

## 偵錯文字
@export
var debug_log : Node = null

var pid := 0


# GDScript ===================

func _ready () :
	G.on_print(func(msg):
		self.debug_log.add_text(msg + "\n")
	, "test_process")

func _exit_tree () :
	G.off_print("test_process")

# Extends ====================

# Public =====================

func test_create () :
	if self.pid != 0 : return
	var proc = UREQ.acc(&"Uzil:Util").process
	
	if not proc.is_supported() :
		G.print("process: skip (not PC)")
		return
	
	var process_name := "_uzil_test_process"
	var script := "sleep 100"
	if OS.get_name() == "Windows" :
		script = "timeout /t 100 /nobreak >nul"
	var is_sub_proc := true
	
	self.pid = proc.create(process_name, script, is_sub_proc)
	var path : String = proc.get_pid_path(process_name)
	G.print("create pid=%s path=%s running=%s mem=%s" % [
		self.pid, path, proc.is_running(self.pid), proc.get_pid(process_name)
	])
	
	var file_pid := -1
	if FileAccess.file_exists(path) :
		var file := FileAccess.open(path, FileAccess.READ)
		if file != null :
			file_pid = file.get_as_text().strip_edges().to_int()
	G.print("pid file=%s" % [file_pid])


func test_close () :
	if self.pid == 0 : return
	self.pid = 0
	
	var proc = UREQ.acc(&"Uzil:Util").process
	var proc_name = proc.get_name(self.pid)
	var proc_path : String = proc.get_pid_path(proc_name)
	
	var err : Error = proc.close(self.pid)
	G.print("close err=%s running=%s file_exists=%s mem=%s" % [
		err, proc.is_running(self.pid), FileAccess.file_exists(proc_path), proc.get_pid(proc_name)
	])

func test_quit () :
	UREQ.acc(&"Uzil:Util").process.quit()
