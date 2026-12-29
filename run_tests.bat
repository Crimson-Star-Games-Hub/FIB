@echo off
rem Passa els tests. Sense arguments, tots; tambe: run_tests.bat 0/5  o  run_tests.bat panic npc_lod
setlocal
call "%~dp0find_godot.bat" || exit /b 1
"%GODOT_BIN%" --headless --path "%~dp0fib" --script res://tests/run_tests.gd -- %*
exit /b %ERRORLEVEL%
