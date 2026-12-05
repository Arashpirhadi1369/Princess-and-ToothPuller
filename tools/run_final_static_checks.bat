@echo off
setlocal
cd /d "%~dp0.."
where python >nul 2>&1
if errorlevel 1 (
  echo Python not found. Optional: install Python plus Pillow and numpy.
  exit /b 1
)
for %%T in (validate_release_v290.py validate_release.py validate_menu_v280.py validate_menu_v282.py validate_character_art.py validate_art_v24.py validate_ui_v25.py) do (
  echo Checking %%T...
  python "tests\%%T"
  if errorlevel 1 goto failed
)
echo PASS - static validation suite.
exit /b 0
:failed
echo FAILED - see messages above.
exit /b 1
