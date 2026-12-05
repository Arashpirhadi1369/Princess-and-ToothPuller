@echo off
setlocal
cd /d "%~dp0.."
set "GODOT_EXE=%~1"
if not defined GODOT_EXE set "GODOT_EXE=godot"
if not exist "build\android" mkdir "build\android"
echo Release APK requires your OWN correctly configured Android release keystore.
echo Do not share the keystore password; use Godot Editor Settings and Export preset.
"%GODOT_EXE%" --headless --path . --import
if errorlevel 1 goto failed
"%GODOT_EXE%" --headless --path . --export-release "Android" "build/android/PrincessToothPuller_RELEASE.apk"
if errorlevel 1 goto failed
echo Release APK export ready: build\android\PrincessToothPuller_RELEASE.apk
echo Verify the package signature and install/update on a device before publication.
exit /b 0
:failed
echo Release export failed. Ensure release keystore, Java SDK, Android SDK and Godot export templates are set.
exit /b 1
