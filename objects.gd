## Cards autoload
extends Node

## my thesis for writing it this way is that it will be easier to prototype stuff
## partially cus I'm just copying the pattern I did for bellua
## I can refactor and make stuff into a base class + child classes later

## "ObjectData" can represent either a card OR an item
## I will design cards and items as pairs 99% of the time
## OCATIONALLY this relationship will be broken

## short_title -> CardData
var data:Dictionary[String, ObjectData]
var data_raw:Array[ObjectData] = [
	ObjectData.new(
		"magnet", ## short_title/uid
		{ ## attributes
			"title": "Magnet",
			"spawn_item_short_title": "magnet",
			"description": func (_card:Card) -> String: return "Draw a card when placed on the scale.",
			
		},
		{ ## game event callbacks
			
		}
	),
	ObjectData.new(
		"test2",
		{ ## attributes
			
		},
		{ ## game event callbacks
			
		}
	)
]

func _ready() -> void:
	for object_data:ObjectData in data_raw:
		assert(not data.has(object_data.short_title), "CARD DATA ERROR: duplicate short_title \"%s\"" % object_data.short_title)
		data[object_data.short_title] = object_data
	
