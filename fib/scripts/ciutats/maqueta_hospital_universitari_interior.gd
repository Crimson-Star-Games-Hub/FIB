extends RefCounted
## Maqueta de l'interior de l'**Hospital Universitari de Terrassa**: planta baixa.
## Taula per a `maqueta_world.gd`; l'escena hereta de `maqueta_interior.tscn`.
##
## X cap a l'est, Z cap al sud. S'hi entra pel sud (z 11,4).
##   z  4..11,4      vestíbul i recepció
##   z -3,4..3,4     consultes a ponent, laboratori a llevant, passadís al mig
##   z -11,4..-4     les dues sales de llits
## Els llits són les lliteres modernes del kit `HUT_` (amb el pal de sèrums).

const INTERIOR := true
const HORA := 11.0
const SOL := [55.0, 25.0, 1.6]
const ARRIBADA := [0.0, 0.2, 8.0, 0.0]
const LIMITS := [14.0, -12.5, 12.5]
const SORTIDES := [
	["hospital_universitari", &"hospital_universitari_from_interior", "L'EXTERIOR", 0.0, 0.0, 11.4, 2.8, 0.8, "porta"],
]
const COLOR_LLUM := Color(0.82, 0.90, 0.84)
const ALT := 6.0
const MUR := "MAT_KcConcreteWhite"
const SOSTRE := "MAT_KcConcreteWhite"
const FIX := {"clavada": true}

const TERRES := [
	[-14, 14, -12, 12, 0.0, "MAT_KcMarbleWhite", -0.5, MUR],
	# Paret sud, amb el buit de la porta (x -1,4..1,4) i la llinda
	[-14, -1.4, 11.4, 12.0, ALT, MUR, 0.0, MUR],
	[1.4, 14, 11.4, 12.0, ALT, MUR, 0.0, MUR],
	[-1.4, 1.4, 11.4, 12.0, ALT, MUR, 3.2, MUR],
	# Parets nord, oest i est
	[-14, 14, -12.0, -11.4, ALT, MUR, 0.0, MUR],
	[-14, -13.4, -12, 12, ALT, MUR, 0.0, MUR],
	[13.4, 14, -12, 12, ALT, MUR, 0.0, MUR],
	# Arrambador d'1,25 m a totes les parets exteriors
	[-13.4, -13.28, -11.4, 11.4, 1.25, "MAT_KcSlate", 0.0, "MAT_KcSlate"],
	[13.28, 13.4, -11.4, 11.4, 1.25, "MAT_KcSlate", 0.0, "MAT_KcSlate"],
	[-13.4, 13.4, -11.4, -11.28, 1.25, "MAT_KcSlate", 0.0, "MAT_KcSlate"],
	[-13.4, -1.6, 11.28, 11.4, 1.25, "MAT_KcSlate", 0.0, "MAT_KcSlate"],
	[1.6, 13.4, 11.28, 11.4, 1.25, "MAT_KcSlate", 0.0, "MAT_KcSlate"],
	# Particions del passadís central
	[-13.4, -1.6, 3.4, 4.0, ALT, MUR, 0.0, MUR],
	[1.6, 13.4, 3.4, 4.0, ALT, MUR, 0.0, MUR],
	[-13.4, -1.6, -4.0, -3.4, ALT, MUR, 0.0, MUR],
	[1.6, 13.4, -4.0, -3.4, ALT, MUR, 0.0, MUR],
	[-1.9, -1.6, -3.4, -0.7, ALT, MUR, 0.0, MUR],
	[-1.9, -1.6, 0.7, 3.4, ALT, MUR, 0.0, MUR],
	[1.6, 1.9, -3.4, -0.7, ALT, MUR, 0.0, MUR],
	[1.6, 1.9, 0.7, 3.4, ALT, MUR, 0.0, MUR],
	# Costats del passadís de les sales de llits, amb una porta a cada sala
	[-1.9, -1.6, -11.4, -7.7, ALT, MUR, 0.0, MUR],
	[-1.9, -1.6, -6.3, -4.0, ALT, MUR, 0.0, MUR],
	[1.6, 1.9, -11.4, -7.7, ALT, MUR, 0.0, MUR],
	[1.6, 1.9, -6.3, -4.0, ALT, MUR, 0.0, MUR],
	# Cel ras sencer
	[-14, 14, -12, 12, ALT + 0.6, SOSTRE, ALT, SOSTRE],
]

const PECES := [
	# --- Vestíbul: taulell de recepció, cadires d'espera i bàscula -------------------------
	["RV_LabBench", 0.0, 0, 6.5, 180],
	["RV_ChairFolding", -7.0, 0, 8.5, 180],
	["RV_ChairFolding", -6.0, 0, 8.5, 180],
	["RV_ChairFolding", -5.0, 0, 8.5, 180],
	["RV_ChairFolding", 5.0, 0, 8.5, 180],
	["RV_ChairFolding", 6.0, 0, 8.5, 180],
	["RV_ChairFolding", 7.0, 0, 8.5, 180],
	["RV_WheelchairImprovised", 3.5, 0, 9.5, 30],
	["RV_MedicalScale", -2.8, 0, 10.6, 0],
	["HUT_Placa", 4.5, 1.9, 11.35, 180, FIX],
	# --- Consultes externes (ponent) ---------------------------------------------------------
	["RV_ExamChair", -8.0, 0, -1.0, 0],
	["RV_XRayMachine", -4.8, 0, 1.8, 0],
	["RV_FirstAidCabinet", -13.4, 1.6, 0.0, 90, FIX],
	["RV_Crutches", -13.42, 0.2, -2.0, 90, FIX],
	# --- Laboratori i farmàcia (llevant) -------------------------------------------------------
	["RV_LabBench", 6.0, 0, -2.6, 180],
	["RV_Autoclave", 10.5, 0, -2.9, 0],
	["RV_GasCylinderRack", 12.6, 0, -2.8, 0],
	["RV_SampleFridge", 12.6, 0, 1.5, -90],
	["RV_LaundryCart", 3.2, 0, -2.2, 90],
	# --- Sales de llits ---------------------------------------------------------------------------
	["HUT_Llitera", -11.0, 0, -9.8, 0],
	["HUT_Llitera", -8.8, 0, -9.8, 0],
	["HUT_Llitera", -6.6, 0, -9.8, 0],
	["HUT_Llitera", -4.4, 0, -9.8, 0],
	["HUT_Llitera", 4.4, 0, -9.8, 0],
	["HUT_Llitera", 6.6, 0, -9.8, 0],
	["HUT_Llitera", 8.8, 0, -9.8, 0],
	["HUT_Llitera", 11.0, 0, -9.8, 0],
	["RV_BabyIncubator", -12.8, 0, -5.0, 0],
	["RV_BiohazardBin", -12.8, 0, -10.6, 0],
	["RV_MorgueDrawers", 12.3, 0, -10.2, 0],
	# --- Plafons del cel ras --------------------------------------------------------------------------
	["RV_CeilingOpalBowl", 0.0, ALT, 9.0, 0, FIX],
	["RV_CeilingOpalBowl", 0.0, ALT, 0.0, 0, FIX],
	["RV_CeilingOpalBowl", 0.0, ALT, -8.0, 0, FIX],
	["RV_CeilingOpalBowl", -7.0, ALT, 0.0, 0, FIX],
	["RV_CeilingOpalBowl", 7.0, ALT, 0.0, 0, FIX],
	["RV_CeilingOpalBowl", -7.0, ALT, -8.0, 0, FIX],
	["RV_CeilingOpalBowl", 7.0, ALT, -8.0, 0, FIX],
]

const PASSOS := [
	[0, 0, 8.0], [0, 0, 2.0], [0, 0, -6.0], [0, 0, -10.8],
	[-7.0, 0, 0.0], [7.0, 0, 0.0], [-7.0, 0, -8.0], [7.0, 0, -8.0],
	[-1.75, 0, -7.0], [1.75, 0, -7.0], [-1.75, 0, 0.0], [1.75, 0, 0.0],
]

const LLUMS := [
	[0, 5.2, 9.0, 12.0, 3.4, COLOR_LLUM], [-6.0, 5.2, 8.0, 10.0, 2.8, COLOR_LLUM], [6.0, 5.2, 8.0, 10.0, 2.8, COLOR_LLUM],
	[0, 5.2, 0.0, 11.0, 3.2, COLOR_LLUM], [0, 5.2, -8.0, 11.0, 3.2, COLOR_LLUM],
	[-7.0, 5.2, 0.0, 10.0, 2.8, COLOR_LLUM], [7.0, 5.2, 0.0, 10.0, 2.8, COLOR_LLUM],
	[-7.0, 5.2, -8.0, 11.0, 3.2, COLOR_LLUM], [7.0, 5.2, -8.0, 11.0, 3.2, COLOR_LLUM],
]

const FONS := {}

const VISTES := {
	"1_entrada": [0, 1.6, 9.5, 0, 2, -6],
	"2_recepcio": [6.0, 1.6, 10.0, -4, 3, 2],
	"3_passadis": [0, 1.6, 2.5, 0, 3, -11],
	"4_consultes": [-11.0, 1.6, 2.5, -2, 2, -1],
	"5_laboratori": [3.0, 1.6, 2.0, 10, 3, -3],
	"6_llits_a": [-2.0, 1.6, -5.0, -10, 3, -11],
	"7_llits_b": [2.0, 1.6, -5.0, 10, 3, -11],
}
