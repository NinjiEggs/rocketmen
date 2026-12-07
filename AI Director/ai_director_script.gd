extends Node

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
@export var favorOverride : EventParameters.eventTypes
var directorFavor : EventParameters.eventTypes

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if enableFavorOverride == false:
		var randOfThree : int = randi_range(1, 3)
		match randOfThree:
			1:
				directorFavor = EventParameters.eventTypes.NORMAL
			2:
				directorFavor = EventParameters.eventTypes.WEATHER
			3:
				directorFavor = EventParameters.eventTypes.VIOLENT
	else:
		directorFavor = favorOverride
	
	#if timerOverride != 0:
		#$"Event Timer".wait_time = timerOverride
	
	for eachEvent in allowedEvents:
		match eachEvent.eventType:
			EventParameters.eventTypes.NORMAL:
				normalEvents.append(eachEvent)
			EventParameters.eventTypes.WEATHER:
				weatherEvents.append(eachEvent)
			EventParameters.eventTypes.VIOLENT:
				violentEvents.append(eachEvent)

func _on_event_timer_timeout() -> void:
	var nextEventType : EventParameters.eventTypes
	var checkBias : int = randi_range(0, 100)
	if checkBias <= favorInfluence:
		nextEventType = directorFavor
	else:
		var randEvent : int = randi_range(1, 3)
		match randEvent:
			1:
				nextEventType = EventParameters.eventTypes.NORMAL
				print("Normal")
			2:
				nextEventType = EventParameters.eventTypes.WEATHER
				print("Weather")
			3:
				nextEventType = EventParameters.eventTypes.VIOLENT
				print("Violent")
	activateEvent(nextEventType)
	print("TIMER FIRED")
	

func activateEvent(eventToActivate : EventParameters.eventTypes) -> void:
	match eventToActivate:
		EventParameters.eventTypes.NORMAL:
			var randomEvent = normalEvents.pick_random()
			reattachScript(randomEvent)
		EventParameters.eventTypes.WEATHER:
			var randomEvent = weatherEvents.pick_random()
			reattachScript(randomEvent)
		EventParameters.eventTypes.VIOLENT                 :
			var randomEvent = violentEvents.pick_random()
			reattachScript(randomEvent)


func reattachScript(eventToReattach : Event) -> void:
	var eventScript = load(eventToReattach.eventScript)
	$"Event Handler".set_script(eventScript)
	$"Event Handler".notification(NOTIFICATION_READY)
