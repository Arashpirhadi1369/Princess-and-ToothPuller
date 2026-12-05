@echo off
setlocal
set "GODOT_EXE=%~1"
if "%GODOT_EXE%"=="" set "GODOT_EXE=godot"
cd /d "%~dp0.."
echo Import project resources...
"%GODOT_EXE%" --headless --path . --import
if errorlevel 1 exit /b 1
echo Test v2.8 interactive menu...
"%GODOT_EXE%" --headless --path . --script res://tests/menu_v280_smoke_test.gd
if errorlevel 1 exit /b 1
echo Menu runtime test passed.
endlocal
