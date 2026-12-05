@echo off
setlocal
cd /d "%~dp0.."
set "GODOT_EXE=%~1"
if not defined GODOT_EXE set "GODOT_EXE=godot"
if not exist "build\android" mkdir "build\android"
echo Android DEBUG export for DEVICE TESTING only (not a production signed APK).
"%GODOT_EXE%" --headless --path . --import
if errorlevel 1 goto failed
"%GODOT_EXE%" --headless --path . --export-debug "Android" "build/android/PrincessToothPuller_DEBUG.apk"
if errorlevel 1 goto failed
echo Debug APK ready: build\android\PrincessToothPuller_DEBUG.apk
exit /b 0
:failed
echo Android export failed. Configure JDK, Android SDK, Godot templates and debug keystore.
exit /b 1
