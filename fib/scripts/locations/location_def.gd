extends RefCounted
## Fitxa d'una ubicació: tot el que el joc ha de saber d'un lloc, en un sol fitxer.
##
## Cada lloc té el seu script a `scripts/locations/<id>.gd`, que hereta d'aquest i
## omple els camps a `_init()`. `LocationRegistry` els reuneix i d'allà en surten
## les taules que fan servir mapa, transicions, títols, so, llum i decoració.
## Els camps buits volen dir «aquest lloc no en té» i no surten a la taula.

# --- Identitat ----------------------------------------------------------------
## Identificador únic. També és l'id del mapa local.
var id := ""
## Ruta de l'escena.
var scene := ""
## Títol gran en entrar-hi per primer cop (majúscules).
var title := ""
## Títol de les targetes de partida.
var card_title := ""
## Zona visual: la que porten els nodes de llum, decals i decoració de l'escena.
var zone := ""
## Zona de clima de `SkyWeather` (només exteriors).
var weather_zone := ""

# --- So -----------------------------------------------------------------------
## Superfície dels passos si el terra no porta la metadada `surface`.
var footsteps: StringName = &""
## Llit sonor: `interior`, `exterior` i `city` (canvien de nit), `factory` o `bunker`.
var ambience: StringName = &"interior"
## So propi del lloc per punts i hores: `loops`, `calls`, `chimes` i `quiet`.
## El format és a `zone_audio.gd`.
var soundscape: Dictionary = {}

# --- Mapa i transicions -------------------------------------------------------
## Ubicació del mapa provincial a la qual pertany (buit si no n'hi ha).
var provincial: StringName = &""
## Plànol local: `name`, `floors`, `bounds`, `rooms`, `stairs`, `voids`... Els
## `blocks` (`[x0, x1, z0, z1]`) són edificis on no s'entra: donen forma als
## carrers però no tenen nom ni compten com a zona per explorar. Una sala amb
## `reach` es descobreix des d'aquests metres enfora (edificis tancats).
var map: Dictionary = {}
## Sales d'altres mapes que queden explorades en ser aquí: `{map, room}`.
var visit_zones: Array = []
## Arribades **a aquest lloc**: id → `position`, `yaw` i, si el jugador no s'ha
## de baixar al terreny, `keep_height`.
var arrivals: Dictionary = {}
## Arribada quan l'escena s'obre sense venir d'enlloc (editor, proves). Buida,
## el jugador es queda on el posa l'escena.
var default_arrival: StringName = &""
## Portals que uneixen aquest lloc (costat `b`) amb un d'anterior (costat `a`).
var portals: Array = []
## Parada de la caravana (`Caravan`), a les capitals i als llocs amb `stop` a `ProvincialMapData`: `position` i `yaw` del traginer i `look`, la
## llavor del seu aspecte. Opcional, `away`: parells `[flag que el fa marxar, flag que el torna]`; `here`,
## funció `(flags) -> bool` que diu si la parada és aquí, i `truck`, `[posició, gir]` del camió si ve amb ell (si no, és una peça del món).
var caravan: Dictionary = {}
## Spawner amb la gent del lloc (hereta de `npc_roster_spawner.gd`), a les ciutats que es munten amb una
## taula: no el posa l'escena perquè s'hi pot arribar caminant des del districte del costat. Amb
## `place` = `id`, també s'hi senten converses de `converses_npc.json`.
var people := ""
## Llocs que compten per a una missió (objectiu `area`): [[id, posició, radi], ...]
var quest_areas: Array = []
## Parada del tren (`TrainLine`): `position` i `yaw` del cotxe, i `arrival`, on baixa el jugador. Amb
## `trestle`, de quina a quina X (local) va el pont de fusta que porta la via.
var train: Dictionary = {}
## On s'aparca en arribar amb vehicle propi (`RoadTrip`): `position` i `yaw`. Buit, no s'hi arriba amb cotxe.
var parking: Dictionary = {}
## Places per als altres vehicles, `[[x, y, z, gir en graus], ...]`. A cadascuna hi ha de cabre el més gros
## (`RV_TruckMilitary`, 2,5 × 7 m) sense tapar el pas: ho comprova `tools/parking_check.gd`.
var parking_more: Array = []

# --- Aspecte ------------------------------------------------------------------
## Paleta de 6 colors (`ZonePalette`) i noms alternatius de la zona.
var palette: Dictionary = {}
var zone_aliases: Array = []
## `AdvancedLighting`: projector per defecte, VoxelGI, feixos i llums focals.
var light_projector: StringName = &""
var gi: Dictionary = {}
var light_shafts: Array = []
var focal_lights: Array = []
## Configuració d'`AmbientLife`, `DecalPass` i `HeroDressing`.
var ambient_life: Dictionary = {}
var decals: Dictionary = {}
var dressing: Dictionary = {}
## Bassals de `SkyWeather` quan plou.
var puddles: Array = []
