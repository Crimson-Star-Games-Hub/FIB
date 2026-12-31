@echo off
rem Comprova una maqueta de ciutat i en fa captures a temp\maquetes.
rem   maqueta.bat granada                 comprovacio i totes les vistes
rem   maqueta.bat granada --vistes=planta comprovacio i nomes la planta
setlocal
if "%~1"=="" echo Cal el nom de la ciutat: maqueta.bat granada & exit /b 1
call "%~dp0find_godot.bat" || exit /b 1
set "CIUTAT=%~1"
set "EXTRA="
:mes
shift
if "%~1"=="" goto fet
set "EXTRA=%EXTRA% %~1=%~2"
shift
goto mes
:fet
"%GODOT_BIN%" --headless --path "%~dp0fib" --script res://tests/audit_maquetes.gd -- %CIUTAT%
"%GODOT_BIN%" --path "%~dp0fib" --resolution 1600x900 --script res://tools/maqueta_foto.gd -- --ciutat=%CIUTAT% --sortida="%~dp0temp\maquetes" %EXTRA%
echo Captures a %~dp0temp\maquetes
