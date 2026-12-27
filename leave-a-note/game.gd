extends Node2D

@onready var get_http_request = $get
@onready var post_http_request = $post

var loaded = false

var note_clone = preload("res://placed_note.tscn")

func upload_new_note(txt, pos):
	print(txt)
	print(pos)
	var body = JSON.stringify({"note_text": txt, "pos_x": roundi(pos.x), "pos_y": roundi(pos.y)})
	
	post_http_request.request("https://note-server-f7qi.onrender.com/new_note", ["Content-Type: application/json"], HTTPClient.METHOD_POST, body)

func _ready() -> void:
	get_http_request.request("https://note-server-f7qi.onrender.com/all_notes")

func _on_get_request_completed(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	var res = JSON.parse_string(body.get_string_from_utf8())
	if res == null: 
		$CanvasLayer/Label.text = "failed to load notes, please refresh the site" 
		return
	
	$CanvasLayer/Label.visible = false
	loaded = true
	
	for note in res:
		print(note)
		var newNote = note_clone.instantiate()
		newNote.global_position = Vector2(note["pos_x"], note["pos_y"])
		newNote.text = note["note_text"]
		add_child(newNote)
