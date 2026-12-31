class_name RasoHubAudio
extends ZoneAudio
## Identitat sonora d'El Raso: capes posicionals i ambientals del hub.
##
## Cada capa té el seu punt d'origen i la seva franja horària:
##   - `neon`: brunzit elèctric del rètol de neó del MOTEL (capvespre i nit);
##   - `market_chatter`: xerrameca del mercat de la vella gasolinera (obert);
##   - `radio`: una ràdio vella que fuig d'una finestra del barri oest (vespre);
##   - `wires`: vent xiulant entre els cables elèctrics (sempre);
##   - `birds`: ocells de dia a la Plaça Major (matí i tarda).
##
## Els fluxos surten de `AmbienceSoundLibrary.POSITIONAL_LOOPS` (sons propis
## generats amb `tools/make_hub_sounds.py`) i el mòdul es crea des de
## `raso_world.gd` amb el nom `AudioHubRaso`. La feina la fa `ZoneAudio`; aquí
## només hi ha la taula, que es demana per clau de so.

## [clau, nom del node, posició, volum dB, unit_size, max_distance, franja]
const LAYERS: Array = [
	[&"neon", "NeonMotel", Vector3(38.6, 11.0, 1.0), -14.0, 4.5, 30.0, [[18.0, 6.0]]],
	[&"market_chatter", "XerramecaMercat", Vector3(42.0, 2.2, 36.0), -17.0, 5.0, 30.0,
		CommunityScript.MARKET_HOURS],
	[&"radio", "RadioFinestra", Vector3(-38.7, 2.1, 1.5), -20.0, 2.0, 16.0, [[17.0, 23.5]]],
	[&"wires", "VentCables", Vector3(0.0, 6.5, 12.0), -20.0, 7.0, 46.0, []],
	[&"birds", "Ocells", Vector3(2.0, 4.5, -4.0), -19.0, 5.0, 32.0, [[6.0, 19.0]]],
]


func _init() -> void:
	layers = LAYERS


func _layer_key(spec: Array) -> StringName:
	return StringName(spec[0])
