class_name AdvancedLighting
extends Node3D
## Il·luminació avançada de la Fase F: GI voxel beguda, feixos de llum amb
## `FogVolume`, projectors (`light_projector`) per als llums focals i suport
## per als presets de qualitat (SSR i calibratge HDR viuen a `GameSettings`).
##
## Cada escena 3D de joc en porta una instància amb la seva `zone`, col·locada
## després del node del món perquè tota la geometria i els llums dels builders
## ja existeixin quan s'executa `_ready()`. Els nodes que crea són:
##   - un `VoxelGI` amb les dades cuites a `assets/lighting/voxel_gi/<zone>.res`
##     (generades amb `tools/bake_voxel_gi.gd`; només interiors estàtics);
##   - un `FogVolume` amb `FogMaterial` per cada feix de llum de `SHAFTS`;
##   - els `SpotLight3D` focals addicionals de `FOCAL_LIGHTS`, amb projector;
##   - els projectors que faltin als `SpotLight3D` que ja ha creat el món.
##
## Els colors surten de `ZonePalette` (Fase E) perquè la il·luminació avançada
## no introdueixi tons nous fora de la paleta de cada zona. Els projectors són
## màscares procedurals de `LightProjectorLibrary` (sense assets externs).

const LIGHT_PROJECTOR := preload("res://scripts/light_projector_library.gd")
const PALETTE := preload("res://scripts/zone_palette.gd")
const GI_DIR := "res://assets/lighting/voxel_gi/"
## `FogVolume.shape = 3` correspon a SHAPE_BOX (Godot no exposa les constants
## de l'enum al llenguatge d'scripts en aquesta versió).
const FOG_SHAPE_BOX := 3

## Interiors estàtics amb VoxelGI cuit. `subdiv` és l'índex de la propietat de
## Godot (0 = 64, 1 = 128, 2 = 256, 3 = 512): 128 per a sales petites i 64 per
## als volums grans, per mantenir la mida dels `.res` i el cost de render raonables.
const GI_CONFIG := {
	"mansion": {"pos": Vector3(0.0, 6.7, -2.5), "size": Vector3(68.5, 14.0, 62.5), "subdiv": 0},
	"hospital": {"pos": Vector3(0.0, 3.8, 0.0), "size": Vector3(65.0, 8.2, 57.0), "subdiv": 1},
	"esglesia": {"pos": Vector3(0.0, 5.5, 0.0), "size": Vector3(25.5, 12.2, 33.8), "subdiv": 1},
	"ajuntament": {"pos": Vector3(0.0, 7.6, 0.0), "size": Vector3(22.0, 16.4, 22.0), "subdiv": 1},
	"motel": {"pos": Vector3(-1.5, 3.9, 0.0), "size": Vector3(34.0, 9.2, 29.0), "subdiv": 0},
	"casa_raso": {"pos": Vector3(0.0, 1.8, 0.0), "size": Vector3(15.0, 4.4, 13.8), "subdiv": 1},
	"catacumbes": {"pos": Vector3(0.0, 2.5, 1.5), "size": Vector3(27.6, 6.0, 55.0), "subdiv": 0},
	"clavegueram": {"pos": Vector3(0.0, 2.25, -1.9), "size": Vector3(53.5, 5.4, 69.5), "subdiv": 0},
	"bunker": {"pos": Vector3(0.0, 1.7, -6.0), "size": Vector3(37.2, 4.4, 45.4), "subdiv": 1},
	"fabrica_conserves": {"pos": Vector3(0.0, 5.9, 0.0), "size": Vector3(31.0, 12.8, 29.2), "subdiv": 0},
	"fabrica_hierros": {"pos": Vector3(0.0, 5.9, 0.0), "size": Vector3(31.0, 12.8, 29.2), "subdiv": 0},
	"fabrica_textiles": {"pos": Vector3(0.0, 5.9, 0.0), "size": Vector3(31.0, 12.8, 29.2), "subdiv": 0},
	"caos_caridad": {"pos": Vector3(0.0, 3.1, 0.0), "size": Vector3(15.4, 6.6, 13.4), "subdiv": 1},
	"caos_coso": {"pos": Vector3(0.0, 4.1, 0.0), "size": Vector3(34.6, 8.8, 35.0), "subdiv": 0},
	"caos_embajada": {"pos": Vector3(0.0, 3.6, 0.0), "size": Vector3(25.4, 7.6, 21.4), "subdiv": 1},
	"caos_almacen": {"pos": Vector3(0.0, 3.25, 0.0), "size": Vector3(25.4, 6.9, 17.4), "subdiv": 1},
}

## Projector per defecte de cada zona per als `SpotLight3D` que no en portin cap.
const ZONE_PROJECTOR := {
	"mansion": &"deco", "hospital": &"industrial", "esglesia": &"stained",
	"ajuntament": &"skylight", "motel": &"industrial", "casa_raso": &"industrial",
	"catacumbes": &"slit", "clavegueram": &"grate", "bunker": &"emergency",
	"fabrica_conserves": &"industrial", "fabrica_hierros": &"industrial",
	"fabrica_textiles": &"industrial", "raso": &"street", "platja": &"lighthouse",
	"camp_vandals": &"torch", "caos_arrabal": &"street",
	"caos_casco": &"street", "caos_caridad": &"stained", "caos_coso": &"torch",
	"caos_ensanche": &"street", "caos_embajada": &"deco",
	"caos_estacion": &"street", "caos_almacen": &"industrial",
}

## Feixos de llum (`FogVolume`). Cada feix va de `from` a `to`; `color` pot ser
## un rol de `ZonePalette` (primary/secondary/accent/light/glow/dark) o un Color.
const SHAFTS := {
	"mansion": [
		{"from": Vector3(-24.0, 4.2, 27.3), "to": Vector3(-20.5, 0.6, 20.5), "width": 2.6, "density": 0.020, "color": "light", "emission": 0.025},
		{"from": Vector3(24.0, 4.2, 27.3), "to": Vector3(20.5, 0.6, 20.5), "width": 2.6, "density": 0.020, "color": "light", "emission": 0.025},
		{"from": Vector3(-33.3, 4.2, 10.0), "to": Vector3(-27.0, 0.8, 10.0), "width": 2.2, "density": 0.018, "color": "glow", "emission": 0.02},
		{"from": Vector3(33.3, 4.2, 10.0), "to": Vector3(27.0, 0.8, 10.0), "width": 2.2, "density": 0.018, "color": "glow", "emission": 0.02},
		{"from": Vector3(-33.3, 10.4, -2.0), "to": Vector3(-26.0, 6.2, -2.0), "width": 2.0, "density": 0.016, "color": "glow", "emission": 0.018},
	],
	"hospital": [
		{"from": Vector3(20.0, 6.6, -16.0), "to": Vector3(20.0, 0.3, -16.0), "width": 2.6, "density": 0.028, "color": "light", "emission": 0.035},
		{"from": Vector3(-31.4, 4.5, -2.0), "to": Vector3(-26.5, 0.5, -2.0), "width": 2.2, "density": 0.018, "color": "light", "emission": 0.02},
		{"from": Vector3(-12.0, 4.6, 27.4), "to": Vector3(-12.0, 0.5, 22.5), "width": 2.4, "density": 0.018, "color": "light", "emission": 0.02},
		{"from": Vector3(0.0, 5.2, 27.4), "to": Vector3(0.0, 0.5, 22.5), "width": 2.2, "density": 0.016, "color": "glow", "emission": 0.018},
	],
	"esglesia": [
		{"from": Vector3(0.0, 8.1, 14.9), "to": Vector3(0.0, 4.77, 5.47), "width": 2.4, "density": 0.030, "color": "light", "emission": 0.04},
		{"from": Vector3(-7.2, 7.35, -6.0), "to": Vector3(0.8, 0.4, -6.0), "width": 1.8, "density": 0.026, "color": "light", "emission": 0.035},
		{"from": Vector3(7.2, 7.35, -6.0), "to": Vector3(-0.8, 0.4, -6.0), "width": 1.8, "density": 0.026, "color": "light", "emission": 0.035},
		{"from": Vector3(-7.2, 7.35, 6.0), "to": Vector3(0.8, 0.4, 6.0), "width": 1.8, "density": 0.026, "color": "light", "emission": 0.035},
		{"from": Vector3(7.2, 7.35, 6.0), "to": Vector3(-0.8, 0.4, 6.0), "width": 1.8, "density": 0.026, "color": "light", "emission": 0.035},
		{"from": Vector3(0.0, 8.4, -6.0), "to": Vector3(0.0, 0.4, -6.0), "width": 2.0, "density": 0.014, "color": "glow", "emission": 0.018},
		{"from": Vector3(0.0, 8.4, 6.0), "to": Vector3(0.0, 0.4, 6.0), "width": 2.0, "density": 0.014, "color": "glow", "emission": 0.018},
	],
	"ajuntament": [
		{"from": Vector3(0.0, 15.2, 0.0), "to": Vector3(0.0, 4.2, 0.0), "width": 5.0, "density": 0.018, "color": "light", "emission": 0.025},
		{"from": Vector3(-9.7, 7.0, 4.6), "to": Vector3(-5.5, 2.0, 4.6), "width": 2.0, "density": 0.016, "color": "glow", "emission": 0.018},
	],
	"motel": [
		{"from": Vector3(-11.5, 3.35, 0.0), "to": Vector3(-11.5, 0.2, 0.0), "width": 2.2, "density": 0.020, "color": "glow", "emission": 0.025},
		{"from": Vector3(-3.5, 2.85, 0.0), "to": Vector3(-3.5, 0.2, 0.0), "width": 1.5, "density": 0.018, "color": "glow", "emission": 0.022},
		{"from": Vector3(8.5, 2.85, 0.0), "to": Vector3(8.5, 0.2, 0.0), "width": 1.5, "density": 0.018, "color": "glow", "emission": 0.022},
		{"from": Vector3(-17.4, 2.2, -2.5), "to": Vector3(-12.8, 0.4, -2.5), "width": 1.6, "density": 0.016, "color": "light", "emission": 0.018},
	],
	"casa_raso": [
		{"from": Vector3(-7.0, 1.78, 1.7), "to": Vector3(2.5, 0.5, 1.7), "width": 1.5, "density": 0.018, "color": "light", "emission": 0.02},
		{"from": Vector3(7.0, 1.78, -2.6), "to": Vector3(-1.5, 0.6, -2.6), "width": 1.4, "density": 0.016, "color": "light", "emission": 0.018},
		{"from": Vector3(-1.0, 2.86, 2.6), "to": Vector3(-1.0, 0.5, 2.6), "width": 1.6, "density": 0.020, "color": "glow", "emission": 0.025},
	],
	"catacumbes": [
		{"from": Vector3(0.0, 3.1, 27.2), "to": Vector3(0.0, 0.2, 27.2), "width": 2.2, "density": 0.028, "color": "light", "emission": 0.035},
		{"from": Vector3(0.0, 3.3, -5.0), "to": Vector3(0.0, 0.2, -5.0), "width": 1.6, "density": 0.018, "color": "glow", "emission": 0.02},
		{"from": Vector3(0.0, 3.3, 14.0), "to": Vector3(0.0, 0.2, 14.0), "width": 1.6, "density": 0.018, "color": "glow", "emission": 0.02},
	],
	"clavegueram": [
		{"from": Vector3(3.4, 4.2, 27.5), "to": Vector3(3.4, 0.4, 27.5), "width": 2.4, "density": 0.030, "color": "light", "emission": 0.038},
		{"from": Vector3(-3.45, 4.26, 14.0), "to": Vector3(-3.45, 0.4, 14.0), "width": 1.8, "density": 0.022, "color": "glow", "emission": 0.025},
		{"from": Vector3(3.45, 4.26, -12.0), "to": Vector3(3.45, 0.4, -12.0), "width": 1.8, "density": 0.022, "color": "glow", "emission": 0.025},
	],
	"bunker": [
		{"from": Vector3(0.0, 3.7, 7.4), "to": Vector3(0.0, 0.2, 7.4), "width": 1.8, "density": 0.022, "color": "accent", "emission": 0.03},
		{"from": Vector3(0.0, 3.7, -8.15), "to": Vector3(0.0, 0.2, -8.15), "width": 1.8, "density": 0.022, "color": "accent", "emission": 0.03},
		{"from": Vector3(0.0, 3.5, -25.4), "to": Vector3(0.0, 0.2, -25.4), "width": 2.2, "density": 0.020, "color": "glow", "emission": 0.028},
	],
	"fabrica_conserves": [
		{"from": Vector3(-6.0, 10.8, 2.0), "to": Vector3(-5.0, 0.3, 2.5), "width": 3.2, "density": 0.018, "color": "light", "emission": 0.022},
		{"from": Vector3(6.0, 10.8, 2.0), "to": Vector3(5.0, 0.3, 2.5), "width": 3.2, "density": 0.018, "color": "light", "emission": 0.022},
		{"from": Vector3(0.0, 10.8, 7.0), "to": Vector3(0.0, 0.3, 6.0), "width": 2.8, "density": 0.016, "color": "glow", "emission": 0.02},
		{"from": Vector3(-8.0, 3.4, -6.0), "to": Vector3(-8.0, 0.3, -6.0), "width": 2.2, "density": 0.016, "color": "glow", "emission": 0.02},
	],
	"fabrica_hierros": [
		{"from": Vector3(-6.0, 10.8, 2.0), "to": Vector3(-5.0, 0.3, 2.5), "width": 3.2, "density": 0.018, "color": "light", "emission": 0.022},
		{"from": Vector3(6.0, 10.8, 2.0), "to": Vector3(5.0, 0.3, 2.5), "width": 3.2, "density": 0.018, "color": "light", "emission": 0.022},
		{"from": Vector3(0.0, 10.8, 7.0), "to": Vector3(0.0, 0.3, 6.0), "width": 2.8, "density": 0.016, "color": "glow", "emission": 0.02},
		{"from": Vector3(10.4, 3.6, 2.4), "to": Vector3(8.4, 0.3, 2.4), "width": 2.2, "density": 0.022, "color": "accent", "emission": 0.035},
	],
	"fabrica_textiles": [
		{"from": Vector3(-6.0, 10.8, 2.0), "to": Vector3(-5.0, 0.3, 2.5), "width": 3.2, "density": 0.018, "color": "light", "emission": 0.022},
		{"from": Vector3(6.0, 10.8, 2.0), "to": Vector3(5.0, 0.3, 2.5), "width": 3.2, "density": 0.018, "color": "light", "emission": 0.022},
		{"from": Vector3(0.0, 10.8, 7.0), "to": Vector3(0.0, 0.3, 6.0), "width": 2.8, "density": 0.016, "color": "glow", "emission": 0.02},
		{"from": Vector3(6.0, 7.8, 2.0), "to": Vector3(5.0, 0.3, 2.0), "width": 2.6, "density": 0.022, "color": "light", "emission": 0.028},
	],
	"raso": [
		{"from": Vector3(0.0, 4.8, -4.0), "to": Vector3(0.0, 0.2, -4.0), "width": 4.0, "density": 0.010, "color": "glow", "emission": 0.012},
		{"from": Vector3(-6.0, 4.3, -69.0), "to": Vector3(-6.0, 0.2, -69.0), "width": 3.0, "density": 0.010, "color": "glow", "emission": 0.012},
		{"from": Vector3(42.0, 4.2, 35.0), "to": Vector3(42.0, 0.2, 35.0), "width": 3.0, "density": 0.010, "color": "glow", "emission": 0.012},
		{"from": Vector3(19.0, 2.8, -30.5), "to": Vector3(19.0, 0.2, -30.5), "width": 2.4, "density": 0.010, "color": "glow", "emission": 0.012},
	],
	"platja": [
		{"from": Vector3(-38.0, 18.5, -28.0), "to": Vector3(6.0, 2.0, -12.0), "width": 5.8, "density": 0.012, "color": "glow", "emission": 0.028},
		{"from": Vector3(4.8, 1.2, 4.0), "to": Vector3(4.8, 0.2, 4.0), "width": 2.4, "density": 0.012, "color": "accent", "emission": 0.02},
	],
	"camp_vandals": [
		{"from": Vector3(2.2, 2.4, -4.2), "to": Vector3(2.2, 0.2, -4.2), "width": 2.8, "density": 0.014, "color": "accent", "emission": 0.03},
		{"from": Vector3(-3.55, 3.6, -23.9), "to": Vector3(-3.55, 0.3, -23.9), "width": 1.5, "density": 0.013, "color": "glow", "emission": 0.022},
		{"from": Vector3(2.55, 3.6, -23.9), "to": Vector3(2.55, 0.3, -23.9), "width": 1.5, "density": 0.013, "color": "glow", "emission": 0.022},
		{"from": Vector3(-5.75, 3.4, 19.3), "to": Vector3(-5.75, 0.3, 19.3), "width": 1.4, "density": 0.012, "color": "glow", "emission": 0.02},
		{"from": Vector3(4.25, 3.4, 22.4), "to": Vector3(4.25, 0.3, 22.4), "width": 1.4, "density": 0.012, "color": "glow", "emission": 0.02},
	],
	"caos_arrabal": [
		{"from": Vector3(-14.0, 4.2, 5.5), "to": Vector3(-14.0, 0.2, 5.5), "width": 3.2, "density": 0.011, "color": "glow", "emission": 0.014},
		{"from": Vector3(0.0, 5.0, 28.0), "to": Vector3(0.0, 0.2, 28.0), "width": 2.6, "density": 0.010, "color": "light", "emission": 0.012},
	],
	"caos_casco": [
		{"from": Vector3(-12.0, 5.4, 28.0), "to": Vector3(-12.0, 0.2, 28.0), "width": 3.4, "density": 0.011, "color": "glow", "emission": 0.014},
		{"from": Vector3(0.0, 5.2, 36.0), "to": Vector3(0.0, 0.2, 36.0), "width": 3.0, "density": 0.010, "color": "light", "emission": 0.012},
		{"from": Vector3(12.6, 5.2, 12.6), "to": Vector3(12.6, 0.2, 12.6), "width": 2.6, "density": 0.010, "color": "glow", "emission": 0.012},
	],
	"caos_caridad": [
		{"from": Vector3(-3.4, 4.9, -5.6), "to": Vector3(-2.6, 0.2, -1.8), "width": 1.2, "density": 0.022, "color": "light", "emission": 0.03},
		{"from": Vector3(0.0, 4.9, -5.6), "to": Vector3(0.0, 0.2, -1.8), "width": 1.2, "density": 0.022, "color": "light", "emission": 0.03},
		{"from": Vector3(3.4, 4.9, -5.6), "to": Vector3(2.6, 0.2, -1.8), "width": 1.2, "density": 0.022, "color": "glow", "emission": 0.028},
	],
	"caos_coso": [
		{"from": Vector3(0.0, 7.2, -10.6), "to": Vector3(0.0, 0.4, -8.8), "width": 3.2, "density": 0.016, "color": "glow", "emission": 0.024},
		{"from": Vector3(-7.0, 4.2, 0.0), "to": Vector3(-5.0, 0.3, 1.0), "width": 2.4, "density": 0.014, "color": "accent", "emission": 0.026},
		{"from": Vector3(7.0, 4.2, 0.0), "to": Vector3(5.0, 0.3, 1.0), "width": 2.4, "density": 0.014, "color": "accent", "emission": 0.026},
	],
	"caos_ensanche": [
		{"from": Vector3(0.0, 9.5, 0.0), "to": Vector3(0.0, 0.3, 0.0), "width": 6.0, "density": 0.009, "color": "light", "emission": 0.012},
		{"from": Vector3(-27.5, 5.3, 6.2), "to": Vector3(-27.5, 0.2, 6.2), "width": 2.6, "density": 0.010, "color": "glow", "emission": 0.014},
		{"from": Vector3(0.0, 6.5, -27.6), "to": Vector3(0.0, 0.2, -25.2), "width": 5.0, "density": 0.010, "color": "accent", "emission": 0.016},
	],
	"caos_embajada": [
		{"from": Vector3(0.0, 7.1, 4.2), "to": Vector3(0.0, 0.2, 4.2), "width": 4.2, "density": 0.016, "color": "glow", "emission": 0.022},
		{"from": Vector3(0.0, 7.1, -2.2), "to": Vector3(0.0, 0.2, -2.2), "width": 4.0, "density": 0.014, "color": "light", "emission": 0.02},
		{"from": Vector3(0.0, 6.8, -7.2), "to": Vector3(0.0, 0.3, -7.2), "width": 3.2, "density": 0.013, "color": "accent", "emission": 0.018},
	],
	"caos_estacion": [
		{"from": Vector3(0.0, 7.4, -12.0), "to": Vector3(0.0, 0.2, -12.0), "width": 7.0, "density": 0.009, "color": "light", "emission": 0.013},
		{"from": Vector3(-27.0, 6.5, 36.0), "to": Vector3(-27.0, 0.2, 36.0), "width": 5.0, "density": 0.012, "color": "glow", "emission": 0.018},
		{"from": Vector3(28.0, 6.2, 31.5), "to": Vector3(28.0, 0.2, 31.5), "width": 4.2, "density": 0.011, "color": "accent", "emission": 0.016},
	],
	"caos_almacen": [
		{"from": Vector3(-11.8, 4.9, -3.0), "to": Vector3(-1.0, 0.2, -1.0), "width": 2.4, "density": 0.013, "color": "light", "emission": 0.018},
		{"from": Vector3(11.8, 4.9, 1.0), "to": Vector3(1.2, 0.2, 2.0), "width": 2.4, "density": 0.013, "color": "light", "emission": 0.018},
		{"from": Vector3(0.0, 6.3, 5.0), "to": Vector3(0.0, 0.2, 5.0), "width": 4.0, "density": 0.012, "color": "accent", "emission": 0.016},
	],
}

## Llums focals addicionals amb projector. `pos`/`target` posen el focus; si no
## hi ha `target`, apunta cap avall. Els que ja construeixen els mons (església,
## clavegueram, hospital, mansió, llanterna...) reben el projector des del seu
## builder o des de `_apply_projectors()`.
const FOCAL_LIGHTS := {
	"caos_arrabal": [
		{"name": "FocalMercadoArrabal", "pos": Vector3(-14.0, 4.6, 5.5), "target": Vector3(-14.0, 0.0, 5.5), "color": "glow", "energy": 1.1, "range": 14.0, "angle": 58.0, "projector": &"street"},
		{"name": "FocalControlArrabal", "pos": Vector3(0.0, 5.2, 36.0), "target": Vector3(0.0, 0.0, 36.0), "color": "light", "energy": 0.9, "range": 13.0, "angle": 56.0, "projector": &"street"},
	],
	"caos_casco": [
		{"name": "FocalCatedralCasco", "pos": Vector3(0.0, 8.0, -19.5), "target": Vector3(0.0, 3.0, -27.0), "color": "glow", "energy": 1.2, "range": 26.0, "angle": 52.0, "projector": &"street", "volumetric": 1.1},
		{"name": "FocalPlazaCasco", "pos": Vector3(0.0, 6.5, 8.0), "target": Vector3(0.0, 0.0, 8.0), "color": "light", "energy": 1.0, "range": 20.0, "angle": 58.0, "projector": &"street", "volumetric": 1.0},
	],
	"caos_caridad": [
		{"name": "FocalAltarCaridad", "pos": Vector3(4.6, 4.1, 0.0), "target": Vector3(5.9, 1.0, 0.0), "color": "glow", "energy": 1.2, "range": 10.0, "angle": 44.0, "projector": &"stained", "volumetric": 1.2},
	],
	"caos_coso": [
		{"name": "FocalPalcoCoso", "pos": Vector3(0.0, 6.0, -8.8), "target": Vector3(0.0, 0.2, -8.8), "color": "glow", "energy": 1.6, "range": 16.0, "angle": 48.0, "projector": &"torch", "shadow": true, "volumetric": 1.5},
		{"name": "FocalArenaCoso", "pos": Vector3(0.0, 8.0, 2.0), "target": Vector3(0.0, 0.0, 2.0), "color": "light", "energy": 1.1, "range": 18.0, "angle": 60.0, "projector": &"torch", "volumetric": 1.2},
	],
	"caos_ensanche": [
		{"name": "FocalObraEnsanche", "pos": Vector3(0.0, 8.0, 2.5), "target": Vector3(0.0, 0.2, 0.0), "color": "light", "energy": 1.3, "range": 22.0, "angle": 58.0, "projector": &"street", "volumetric": 1.1},
		{"name": "FocalEmbajadaEnsanche", "pos": Vector3(0.0, 5.5, -21.0), "target": Vector3(0.0, 4.0, -27.8), "color": "glow", "energy": 1.5, "range": 22.0, "angle": 50.0, "projector": &"deco", "volumetric": 1.0},
	],
	"caos_embajada": [
		{"name": "FocalSalonEmbajada", "pos": Vector3(0.0, 5.8, 4.2), "target": Vector3(0.0, 0.4, 4.2), "color": "glow", "energy": 1.9, "range": 16.0, "angle": 52.0, "projector": &"deco", "shadow": true, "volumetric": 1.5},
		{"name": "FocalDespachoEmbajada", "pos": Vector3(0.0, 5.4, -7.4), "target": Vector3(0.0, 0.6, -7.4), "color": "accent", "energy": 1.4, "range": 12.0, "angle": 46.0, "projector": &"deco", "volumetric": 1.2},
	],
	"caos_estacion": [
		{"name": "FocalAndenEstacion", "pos": Vector3(0.0, 7.8, -2.0), "target": Vector3(0.0, 0.2, 2.0), "color": "light", "energy": 1.4, "range": 24.0, "angle": 58.0, "projector": &"street", "shadow": true, "volumetric": 1.2},
		{"name": "FocalCorralesHorda", "pos": Vector3(-27.0, 4.4, 31.0), "target": Vector3(-27.0, 0.4, 36.0), "color": "glow", "energy": 1.1, "range": 15.0, "angle": 50.0, "projector": &"street", "volumetric": 1.0},
		{"name": "FocalAlmacenMuelle", "pos": Vector3(28.0, 4.6, 30.6), "target": Vector3(28.0, 1.2, 32.0), "color": "accent", "energy": 1.3, "range": 13.0, "angle": 48.0, "projector": &"street", "volumetric": 1.1},
	],
	"caos_almacen": [
		{"name": "FocalNauAlmacen", "pos": Vector3(0.0, 5.8, 2.5), "target": Vector3(0.0, 0.4, 2.0), "color": "accent", "energy": 1.3, "range": 16.0, "angle": 54.0, "projector": &"industrial", "volumetric": 1.3},
		{"name": "FocalJaulaAlmacen", "pos": Vector3(6.0, 4.8, 5.6), "target": Vector3(9.0, 0.6, 5.6), "color": "light", "energy": 1.1, "range": 11.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.0},
	],
	"mansion": [
		{"name": "FocalBanquet", "pos": Vector3(-24.0, 5.9, 11.5), "color": "light", "energy": 1.5, "range": 16.0, "angle": 46.0, "projector": &"deco", "volumetric": 1.2},
		{"name": "FocalBall", "pos": Vector3(24.0, 5.9, 11.5), "color": "light", "energy": 1.5, "range": 16.0, "angle": 46.0, "projector": &"deco", "volumetric": 1.2},
	],
	"hospital": [
		{"name": "FocalPassadisNord", "pos": Vector3(0.0, 5.45, -8.0), "color": "light", "energy": 0.95, "range": 9.0, "angle": 40.0, "projector": &"industrial", "volumetric": 1.2},
		{"name": "FocalPassadisSud", "pos": Vector3(0.0, 5.45, 14.0), "color": "light", "energy": 0.95, "range": 9.0, "angle": 40.0, "projector": &"industrial", "volumetric": 1.2},
	],
	"ajuntament": [
		{"name": "FocalAtrium", "pos": Vector3(0.0, 14.6, 0.0), "color": "light", "energy": 2.0, "range": 24.0, "angle": 48.0, "projector": &"skylight", "shadow": true, "volumetric": 2.2},
	],
	"motel": [
		{"name": "FocalRecepcio", "pos": Vector3(-11.5, 3.45, 0.0), "color": "glow", "energy": 1.35, "range": 11.0, "angle": 42.0, "projector": &"industrial", "volumetric": 1.3},
		{"name": "FocalPassadisOest", "pos": Vector3(-1.5, 2.85, 0.0), "color": "glow", "energy": 0.9, "range": 8.0, "angle": 38.0, "projector": &"industrial", "volumetric": 1.1},
		{"name": "FocalPassadisEst", "pos": Vector3(9.0, 2.85, 0.0), "color": "glow", "energy": 0.9, "range": 8.0, "angle": 38.0, "projector": &"industrial", "volumetric": 1.1},
	],
	"casa_raso": [
		{"name": "FocalMenjador", "pos": Vector3(-1.0, 2.85, 2.6), "color": "glow", "energy": 1.7, "range": 8.0, "angle": 50.0, "projector": &"industrial", "shadow": true, "volumetric": 1.2},
		{"name": "FocalCuina", "pos": Vector3(-3.9, 3.05, -2.5), "color": "light", "energy": 0.9, "range": 7.0, "angle": 38.0, "projector": &"industrial", "volumetric": 1.0},
	],
	"catacumbes": [
		{"name": "FocalGaleriaNord", "pos": Vector3(0.0, 3.05, -13.5), "color": "glow", "energy": 0.9, "range": 8.0, "angle": 36.0, "projector": &"slit", "volumetric": 1.2},
		{"name": "FocalGaleriaSud", "pos": Vector3(0.0, 3.05, 7.0), "color": "glow", "energy": 0.9, "range": 8.0, "angle": 36.0, "projector": &"slit", "volumetric": 1.2},
	],
	"clavegueram": [
		{"name": "FocalGaleriaOest", "pos": Vector3(0.0, 4.1, -8.0), "color": "glow", "energy": 1.1, "range": 9.0, "angle": 42.0, "projector": &"grate", "volumetric": 1.4},
		{"name": "FocalGaleriaEst", "pos": Vector3(0.0, 4.1, 12.0), "color": "glow", "energy": 1.1, "range": 9.0, "angle": 42.0, "projector": &"grate", "volumetric": 1.4},
	],
	"bunker": [
		{"name": "FocalControlOest", "pos": Vector3(-8.8, 3.85, -16.4), "color": "accent", "energy": 1.3, "range": 10.0, "angle": 40.0, "projector": &"emergency", "volumetric": 1.4},
		{"name": "FocalControlEst", "pos": Vector3(8.8, 3.85, -16.4), "color": "accent", "energy": 1.3, "range": 10.0, "angle": 40.0, "projector": &"emergency", "volumetric": 1.4},
		{"name": "FocalVestibul", "pos": Vector3(0.0, 3.85, 7.4), "color": "accent", "energy": 1.1, "range": 9.0, "angle": 40.0, "projector": &"emergency", "volumetric": 1.3},
	],
	"fabrica_conserves": [
		{"name": "FocalNauOest", "pos": Vector3(-8.0, 6.65, -4.0), "color": "glow", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
		{"name": "FocalNauEst", "pos": Vector3(8.0, 6.65, -4.0), "color": "glow", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
		{"name": "FocalNauSud", "pos": Vector3(0.0, 6.65, 4.0), "color": "light", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
	],
	"fabrica_hierros": [
		{"name": "FocalNauOest", "pos": Vector3(-8.0, 6.65, -4.0), "color": "glow", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
		{"name": "FocalNauEst", "pos": Vector3(8.0, 6.65, -4.0), "color": "glow", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
		{"name": "Focal Forja", "pos": Vector3(10.7, 3.2, 2.4), "color": "accent", "energy": 1.4, "range": 10.0, "angle": 44.0, "projector": &"torch", "volumetric": 1.5},
		{"name": "FocalNauSud", "pos": Vector3(0.0, 6.65, 4.0), "color": "light", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
	],
	"fabrica_textiles": [
		{"name": "FocalNauOest", "pos": Vector3(-8.0, 6.65, -4.0), "color": "glow", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
		{"name": "FocalNauEst", "pos": Vector3(8.0, 6.65, -4.0), "color": "glow", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
		{"name": "FocalNauSud", "pos": Vector3(0.0, 6.65, 4.0), "color": "light", "energy": 1.2, "range": 13.0, "angle": 46.0, "projector": &"industrial", "volumetric": 1.3},
	],
	"raso": [
		{"name": "FocalPlaca", "pos": Vector3(0.0, 4.7, -4.0), "color": "glow", "energy": 1.2, "range": 12.0, "angle": 46.0, "projector": &"street", "volumetric": 1.0},
		{"name": "FocalAjuntament", "pos": Vector3(19.0, 2.9, -30.5), "color": "glow", "energy": 1.1, "range": 10.0, "angle": 44.0, "projector": &"street", "volumetric": 1.0},
		{"name": "FocalEsglesia", "pos": Vector3(-28.0, 2.9, -30.5), "color": "glow", "energy": 1.0, "range": 10.0, "angle": 44.0, "projector": &"street", "volumetric": 1.0},
		{"name": "FocalMercat", "pos": Vector3(42.0, 4.3, 35.0), "color": "glow", "energy": 1.2, "range": 12.0, "angle": 46.0, "projector": &"street", "volumetric": 1.0},
	],
	"platja": [
		{"name": "FocalFar", "pos": Vector3(-38.0, 18.7, -28.0), "target": Vector3(10.0, 1.5, -10.0),
			"color": "glow", "energy": 4.2, "range": 95.0, "angle": 16.0, "angle_attenuation": 0.8,
			"projector": &"lighthouse", "volumetric": 4.0},
	],
	"camp_vandals": [
		{"name": "FocalFoguera", "pos": Vector3(2.2, 2.4, -4.2), "color": "accent", "energy": 1.8, "range": 9.0, "angle": 55.0, "projector": &"torch", "volumetric": 1.6},
		{"name": "FocalTorxaTron", "pos": Vector3(-3.55, 3.6, -23.9), "color": "glow", "energy": 1.3, "range": 9.0, "angle": 46.0, "projector": &"torch", "volumetric": 1.3},
		{"name": "FocalTorxaTronEst", "pos": Vector3(2.55, 3.6, -23.9), "color": "glow", "energy": 1.3, "range": 9.0, "angle": 46.0, "projector": &"torch", "volumetric": 1.3},
	],
}

@export var zone: String = ""

var _shaft_count := 0
var _focal_count := 0
var _projector_count := 0
var _gi_node: VoxelGI


func _ready() -> void:
	if zone.is_empty():
		return
	add_to_group("advanced_lighting")
	_build()
	set_meta(&"fib_lighting_built", true)


static func gi_data_path(zone_name: String) -> String:
	return GI_DIR + zone_name + ".res"


static func zones() -> Array:
	return ZONE_PROJECTOR.keys()


static func gi_zones() -> Array:
	return GI_CONFIG.keys()


static func shaft_count_for(zone_name: String) -> int:
	return (SHAFTS.get(zone_name, []) as Array).size()


static func focal_count_for(zone_name: String) -> int:
	return (FOCAL_LIGHTS.get(zone_name, []) as Array).size()


func _build() -> void:
	_build_voxel_gi()
	_build_shafts()
	_build_focal_lights()
	_apply_projectors()


func _build_voxel_gi() -> void:
	if not GI_CONFIG.has(zone):
		return
	var path := gi_data_path(zone)
	if not ResourceLoader.exists(path):
		push_warning("AdvancedLighting: falta la GI cuita de '%s' (%s)" % [zone, path])
		return
	var data := load(path) as VoxelGIData
	if data == null:
		return
	var cfg: Dictionary = GI_CONFIG[zone]
	var vgi := VoxelGI.new()
	vgi.name = "VoxelGI"
	vgi.position = cfg["pos"]
	vgi.size = cfg["size"]
	vgi.subdiv = int(cfg.get("subdiv", 0))
	vgi.data = data
	vgi.set_meta(&"fib_gi_zone", zone)
	add_child(vgi)
	_gi_node = vgi


func _build_shafts() -> void:
	for spec in SHAFTS.get(zone, []):
		var from: Vector3 = spec["from"]
		var to: Vector3 = spec["to"]
		var color := _resolve_color(spec.get("color", "light"))
		var v := make_shaft(self, from, to, float(spec.get("width", 2.0)),
			float(spec.get("density", 0.02)), color, float(spec.get("emission", 0.025)),
			"FogShaft_%d" % _shaft_count)
		if v == null:
			continue
		v.set_meta(&"fib_shaft_zone", zone)
		_shaft_count += 1


func _build_focal_lights() -> void:
	for spec in FOCAL_LIGHTS.get(zone, []):
		var pos: Vector3 = spec["pos"]
		var target: Vector3 = spec.get("target", pos + Vector3.DOWN)
		var dir := target - pos
		if dir.length_squared() < 0.0001:
			continue
		var light := SpotLight3D.new()
		light.name = String(spec.get("name", "FocalLight_%d" % _focal_count))
		var up := Vector3.UP
		if absf(dir.normalized().dot(Vector3.UP)) > 0.95:
			up = Vector3(0.0, 0.0, 1.0)
		light.transform = Transform3D(Basis.looking_at(dir.normalized(), up), pos)
		light.light_color = _resolve_color(spec.get("color", "glow"))
		light.light_energy = float(spec.get("energy", 1.2))
		light.spot_range = float(spec.get("range", 10.0))
		light.spot_angle = float(spec.get("angle", 40.0))
		light.spot_attenuation = float(spec.get("attenuation", 1.2))
		light.spot_angle_attenuation = float(spec.get("angle_attenuation", 1.1))
		light.light_specular = float(spec.get("specular", 0.6))
		light.light_volumetric_fog_energy = float(spec.get("volumetric", 1.2))
		light.shadow_enabled = bool(spec.get("shadow", false))
		if light.shadow_enabled:
			light.shadow_blur = 1.8
		light.set_meta(&"fib_focal_light", true)
		LIGHT_PROJECTOR.apply(light, StringName(spec.get("projector", ZONE_PROJECTOR.get(zone, &"flashlight"))))
		add_child(light)
		_focal_count += 1


func _apply_projectors() -> void:
	var root := get_parent()
	if root == null:
		return
	var fallback: StringName = StringName(ZONE_PROJECTOR.get(zone, &"flashlight"))
	for node in root.find_children("*", "SpotLight3D", true, false):
		var light := node as SpotLight3D
		if light == null or light.light_projector != null:
			continue
		LIGHT_PROJECTOR.apply(light, _projector_for_light(light, fallback))
		_projector_count += 1


static func _projector_for_light(light: SpotLight3D, fallback: StringName) -> StringName:
	var n := light.name.to_lower()
	if n.contains("flashlight") or n.contains("llanterna"):
		return &"flashlight"
	if n.contains("surgical") or n.contains("quirofan"):
		return &"surgical"
	return fallback


func _resolve_color(source) -> Color:
	if source is Color:
		return source as Color
	return PALETTE.color(zone, String(source))


## Construeix un `FogVolume` en forma de feix entre dos punts. Reutilitzable per
## qualsevol builder que vulgui un feix de llum localitzat.
static func make_shaft(parent: Node3D, from: Vector3, to: Vector3, width: float,
		density: float, color: Color, emission: float = 0.025,
		node_name: String = "FogShaft") -> FogVolume:
	var dir := to - from
	var length := dir.length()
	if length < 0.001 or parent == null:
		return null
	var d := dir / length
	var up := Vector3.UP if absf(d.dot(Vector3.UP)) < 0.95 else Vector3(0.0, 0.0, 1.0)
	var fog := FogVolume.new()
	fog.name = node_name
	fog.shape = FOG_SHAPE_BOX
	fog.size = Vector3(maxf(width, 0.2), maxf(width * 0.85, 0.2), length)
	fog.transform = Transform3D(Basis.looking_at(d, up), (from + to) * 0.5)
	var mat := FogMaterial.new()
	mat.density = maxf(density, 0.001)
	mat.albedo = color
	mat.emission = color * maxf(emission, 0.0)
	mat.edge_fade = 0.55
	mat.height_falloff = 0.0
	fog.material = mat
	fog.set_meta(&"fib_light_shaft", true)
	parent.add_child(fog)
	return fog


func stats() -> Dictionary:
	return {
		"zone": zone,
		"shafts": _shaft_count,
		"focals": _focal_count,
		"projectors_assigned": _projector_count,
		"gi": _gi_node != null,
	}
