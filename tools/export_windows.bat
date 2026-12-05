@echo off
setlocal
cd /d "%~dp0.."
set "GODOT_EXE=%~1"
if not defined GODOT_EXE set "GODOT_EXE=godot"
if not exist "build\windows" mkdir "build\windows"
echo Exporting Princess ^& ToothPuller v2.9.0 FINAL for Windows...
"%GODOT_EXE%" --headless --path . --import
if errorlevel 1 goto failed
"%GODOT_EXE%" --headless --path . --export-release "Windows Desktop" "build/windows/PrincessToothPuller.exe"
if errorlevel 1 goto failed
echo Windows export ready: build\windows\PrincessToothPuller.exe
exit /b 0
:failed
echo Windows export failed. Install Godot export templates and inspect the error above.
exit /b 1
