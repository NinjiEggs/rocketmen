extends Node

enum eventTypes {NORMAL, WEATHER, VIOLENT}

var globalPoints : int = 0

var eventScaleMultiplier : float = 0.01

const timeToCheck : float = 10.0
var timeUntilCheck : float = 0.0

var playerList : Array[Player]

func _process(delta: float) -> void:
	timeUntilCheck += delta
	if timeUntilCheck == timeToCheck:
		globalPoints = 0
		timeUntilCheck = 0
		playerList.clear()
		for i in get_tree().get_nodes_in_group("Player"):
			playerList.append(i)
		for i in playerList:
			globalPoints += i.Points
