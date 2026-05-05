extends CanvasLayer

func _ready() -> void:
	var file: FileAccess = FileAccess.open("res://CREDITS.txt", FileAccess.READ)
	if file == null:
		return
	var content: String = file.get_as_text()
	file.close()
	%CreditsLabel.bbcode_enabled = true
	%CreditsLabel.meta_underlined = true
	%CreditsLabel.text = markdownToBbcode(content)
	%CreditsLabel.meta_clicked.connect(_on_meta_clicked)
	%TitleLabel.meta_clicked.connect(_on_meta_clicked)


func markdownToBbcode(markdown: String) -> String:
	var regexLink: RegEx = RegEx.new()
	regexLink.compile("\\[([^\\]]+)\\]\\(([^)]+)\\)")
	var lines: PackedStringArray = markdown.split("\n")
	var result: PackedStringArray = PackedStringArray()
	
	for line in lines:
		if line.begins_with("## "):
			result.append("[b]" + line.substr(3) + "[/b]")
		elif line.begins_with("# "):
			result.append("[b]" + line.substr(2) + "[/b]")
		else:
			result.append(regexLink.sub(line, "[url=$2]$1[/url]", true))
		
	return "\n".join(result)


func _on_meta_clicked(meta: Variant) -> void:
	OS.shell_open(str(meta))


func _on_close_button_pressed() -> void:
	self.visible = false


func _input(event: InputEvent) -> void:
	if not self.visible:
		return
	var scrollBar: VScrollBar = %CreditsLabel.get_v_scroll_bar()
	if event.is_action_pressed("ui_down", true):
		scrollBar.value += 40
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_up", true):
		scrollBar.value -= 40
		get_viewport().set_input_as_handled()
