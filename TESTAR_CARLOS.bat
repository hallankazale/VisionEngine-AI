@echo off
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" python -m venv .venv
".venv\Scripts\python.exe" -m pip install imageio-ffmpeg==0.6.0
if errorlevel 1 goto end
".venv\Scripts\python.exe" render_character_test.py
:end
pause
