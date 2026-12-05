@echo off
setlocal
set "GODOT_EXE=%~1"
if "%GODOT_EXE%"=="" set "GODOT_EXE=godot"
cd /d "%~dp0.."
echo Step 1 - import Godot resources
"%GODOT_EXE%" --headless --path . --import
if errorlevel 1 exit /b 1
echo Step 2 - run v2.7 runtime smoke test
"%GODOT_EXE%" --headless --path . --script res://tests/qa_v27_smoke_test.gd
if errorlevel 1 exit /b 1
echo Step 3 - run previous release smoke tests
"%GODOT_EXE%" --headless --path . --script res://tests/release_smoke_test.gd
if errorlevel 1 exit /b 1
"%GODOT_EXE%" --headless --path . --script res://tests/ui_v25_smoke_test.gd
if errorlevel 1 exit /b 1
"%GODOT_EXE%" --headless --path . --script res://tests/polish_v26_smoke_test.gd
if errorlevel 1 exit /b 1
echo Step 4 - check interactive native v2.8 main menu
"%GODOT_EXE%" --headless --path . --script res://tests/menu_v280_smoke_test.gd
if errorlevel 1 exit /b 1
echo All Godot runtime tests PASSED.
endlocal
