extends Node
## Prepara la missió d'introducció (la mansió) en entrar a l'escena.
##
## La introducció és una missió completament separada de la resta del joc:
## comença sempre amb un estat net (personatge encara per crear, salut plena,
## inventari buit), sense flags de diàleg heretats i amb les missions pròpies
## de la introducció carregades. Quan el jugador mor, el HUD obre la creació de
## personatge i, en confirmar, es passa al joc principal (`game.tscn`).

const INTRO_QUEST_DIR := "res://quests/introduccio/"


func _enter_tree() -> void:
	GameState.start_intro_character()
	DialogueManager.flags.clear()
	QuestManager.load_quests(INTRO_QUEST_DIR)
