@echo off
rem Troba Godot i en deixa la ruta a GODOT_BIN. L'usen run_tests.bat i run_godot.bat.
rem Si el tens en un altre lloc, defineix la variable d'entorn GODOT_BIN.
if defined GODOT_BIN if exist "%GODOT_BIN%" exit /b 0
set "GODOT_BIN="
for %%G in (
	"F:\Program\Godot_v4.6-stable_win64_console.exe"
	"C:\Jocs\Godot\Godot_v4.6-stable_win64_console.exe"
) do if not defined GODOT_BIN if exist %%G set "GODOT_BIN=%%~G"
if defined GODOT_BIN exit /b 0
for %%N in (godot.exe Godot_v4.6-stable_win64_console.exe) do if not defined GODOT_BIN set "GODOT_BIN=%%~$PATH:N"
if defined GODOT_BIN exit /b 0
echo No trobo Godot 4.6. Defineix la variable d'entorn GODOT_BIN amb la ruta de l'executable.
exit /b 1
