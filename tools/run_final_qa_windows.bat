@echo off
setlocal
cd /d "%~dp0.."
set "GODOT_EXE=%~1"
if not defined GODOT_EXE set "GODOT_EXE=godot"
echo Princess ^& ToothPuller v2.9.0 FINAL - Godot headless checks
"%GODOT_EXE%" --headless --path . --import
if errorlevel 1 goto failed
for %%T in (release_v290_smoke_test.gd menu_v280_smoke_test.gd menu_v282_smoke_test.gd) do (
  echo Running %%T...
  "%GODOT_EXE%" --headless --path . --script "res://tests/%%T"
  if errorlevel 1 goto failed
)
echo PASS - all final Godot menu checks. Gameplay on a real device still requires manual testing.
exit /b 0
:failed
echo FAILED - inspect output above. No release export performed.
exit /b 1
