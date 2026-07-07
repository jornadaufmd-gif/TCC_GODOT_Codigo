extends Control

@onready var coins_counter: Label = $container/coins_container/coins_counter as Label
@onready var timer_counter: Label = $container/timer_container/timer_counter as Label
@onready var score_coutner: Label = $container/score_container/score_coutner as Label
@onready var life_counter: Label = $container/life_container/life_counter as Label
@onready var clock_timer: Timer = $clock_timer as Timer

var minutes := 0
var seconds := 0
@export_range(0, 5) var default_minutes := 1
@export_range(0, 59) var default_seconds := 0

signal time_is_up()
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	coins_counter.text = str("%04d" %Globals.coins) #transforma o texta em variavel int e o %04d faz com qeu fique com quatro zeros  ao inves de um 
	score_coutner.text = str("%06d" %Globals.score)
	life_counter.text = str("%02d" %LifeManager.player_heart)
	timer_counter.text = str("%02d" %default_minutes) + ":" + str("%02d" %default_seconds)
	reset_clock_timer()
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	coins_counter.text = str("%04d" %Globals.coins)
	score_coutner.text = str("%06d" %Globals.score)
	life_counter.text = str("%02d" %LifeManager.player_heart)

	if minutes == 0 and seconds == 0:
		get_tree().change_scene_to_file("res://menu/GameOver.tscn")
		emit_signal("time_is_up")

func _on_clock_timer_timeout() -> void:
	if seconds == 0:
		if minutes > 0:
			minutes -= 1
			seconds = 60
	seconds -= 1
	
	# Persiste o estado no Globals
	Globals.timer_minutes = minutes
	Globals.timer_seconds = seconds
	
	timer_counter.text = str("%02d" % minutes) + ":" + str("%02d" % seconds)

func reset_clock_timer():
	# Se o timer já foi salvo no Globals, restaura o estado salvo
	if Globals.timer_minutes != -1:
		minutes = Globals.timer_minutes
		seconds = Globals.timer_seconds
	else:
		# Primeira vez: usa os valores padrão
		minutes = default_minutes
		seconds = default_seconds
		
	timer_counter.text = str("%02d" % minutes) + ":" + str("%02d" % seconds)
	
	
