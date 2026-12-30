@echo off
rem Obre l'escena principal sense finestra i la tanca: comprova que el joc arrenca.
setlocal
call "%~dp0find_godot.bat" || exit /b 1
"%GODOT_BIN%" --headless --path "%~dp0fib" --scene res://scenes/main.tscn --quit
exit /b %ERRORLEVEL%
