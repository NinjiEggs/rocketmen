extends Node
class_name AI_Director

## All events that are allowed to occur when the Event Timer fires
@export var allowedEvents : Array[Event]
## Overrides the Event Timer's wait time to the new value if it is not equal to 0
#@export var timerOverride : float = 0.0

var normalEvents : Array[Event]
var weatherEvents : Array[Event]
var violentEvents : Array[Event]
## Weighting that will influence how frequent directorFavor will come into play. Recommended between 0 and 100
@export var favorInfluence : int = 5
## enables favorOverride to be used instead of a random directorFavor being chosen
@export var enableFavorOverride : bool = false
## directorFavor will be set to this type instead of a random one on _ready. Must be enabled with enableFavorOverride
@export var favorOverride : EventTypes.eventTypes
var directorFavor : EventTypes.eventTypes

#points
var globalPoints : int = 0
var eventScaleMultiplier : float = 0.01
var playerList : Array[Player]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if enableFavorOverride == false:
		var randOfThree : int = randi_range(1, 3)
		match randOfThree:
			1:
				directorFavor = EventTypes.eventTypes.NORMAL
			2:
				directorFavor = EventTypes.eventTypes.WEATHER
			3:
				directorFavor = EventTypes.eventTypes.VIOLENT
	else:
		directorFavor = favorOverride
	
	#if timerOverride != 0:
		#$"Event Timer".wait_time = timerOverride
	
	for eachEvent in allowedEvents:
		match eachEvent.eventType:
			EventTypes.eventTypes.NORMAL:
				normalEvents.append(eachEvent)
			EventTypes.eventTypes.WEATHER:
				weatherEvents.append(eachEvent)
			EventTypes.eventTypes.VIOLENT:
				violentEvents.append(eachEvent)

func _on_event_timer_timeout() -> void:
	var nextEventType : EventTypes.eventTypes
	var checkBias : int = randi_range(0, 100)
	if checkBias <= favorInfluence:
		nextEventType = directorFavor
	else:
		var randEvent : int = randi_range(1, 3)
		match randEvent:
			1:
				nextEventType = EventTypes.eventTypes.NORMAL
				print("Normal")
			2:
				nextEventType = EventTypes.eventTypes.WEATHER
				print("Weather")
			3:
				nextEventType = EventTypes.eventTypes.VIOLENT
				print("Violent")
	activateEvent(nextEventType)
	print("TIMER FIRED")
	

func activateEvent(eventToActivate : EventTypes.eventTypes) -> void:
	match eventToActivate:
		EventTypes.eventTypes.NORMAL:
			var randomEvent = normalEvents.pick_random()
			reattachScript(randomEvent)
		EventTypes.eventTypes.WEATHER:
			var randomEvent = weatherEvents.pick_random()
			reattachScript(randomEvent)
		EventTypes.eventTypes.VIOLENT                 :
			var randomEvent = violentEvents.pick_random()
			reattachScript(randomEvent)


func reattachScript(eventToReattach : Event) -> void:
	var eventScript = load(eventToReattach.eventScript)
	$"Event Handler".set_script(eventScript)
	$"Event Handler".notification(NOTIFICATION_READY)


func _on_global_points_refresh_timeout() -> void:
	globalPoints = 0
	playerList.clear()
	for i in get_tree().get_nodes_in_group("Player"):
		playerList.append(i)
	for i in playerList:
		globalPoints += i.Points
