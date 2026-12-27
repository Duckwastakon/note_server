extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0

var currentNote = null


func _physics_process(delta: float) -> void:
	var x_dir = Input.get_axis("Left", "Right")
	var y_dir = Input.get_axis("Top", "Down")
	
	$CanvasLayer/pos.text = "x: " + str(roundi(global_position.x)) + "\n" + "y: " + str(roundi(global_position.y))
	if !placing: $place_note.global_position = get_global_mouse_position()
	
	if x_dir:
		velocity.x = x_dir * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	if y_dir:
		velocity.y = y_dir * SPEED
	else:
		velocity.y = move_toward(velocity.y, 0, SPEED)
	if x_dir != 0 || y_dir != 0:
		$AnimationPlayer.play("running")
	else:
		$AnimationPlayer.play("idle")
	
	$Player.flip_h = velocity.x < 0
	
	move_and_slide()

func _on_read_note_area_entered(area: Area2D) -> void:
	currentNote = area
	$CanvasLayer/read_text.visible = true
	$CanvasLayer/note/note_text.text = currentNote.text

func _on_read_note_area_exited(area: Area2D) -> void:
	if currentNote == area:
		currentNote = null
		$CanvasLayer/read_text.visible = false
		$CanvasLayer/note.visible = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("space") and currentNote != null:
		$CanvasLayer/note.visible = !$CanvasLayer/note.visible
	
	if event.is_action_pressed("click") and entered.size() <= 0 and !placing and get_parent().loaded:
		placing = true
		mouse_pos = get_global_mouse_position()
		$CanvasLayer/place_note.visible = true
		$CanvasLayer/place_note/TextEdit.text = ""

var entered = []
var mouse_pos = Vector2.ZERO
var placing = false

func _on_place_note_area_entered(area: Area2D) -> void:
	entered.append(area)
	$place_note/ColorRect.color = Color.from_string("#f19d88", Color.RED)

func _on_place_note_area_exited(area: Area2D) -> void:
	entered.remove_at(entered.find(area))
	
	if entered.size() <= 0:
		$place_note/ColorRect.color = Color.from_string("#d1b178", Color.YELLOW)

var newNoteClone = preload("res://placed_note.tscn")

func _on_place_note_button_up() -> void:
	$CanvasLayer/place_note.visible = false
	var newNote = newNoteClone.instantiate()
	get_parent().add_child(newNote)
	newNote.text = $CanvasLayer/place_note/TextEdit.text
	newNote.global_position = mouse_pos
	get_parent().upload_new_note(newNote.text, mouse_pos);
	placing = false
