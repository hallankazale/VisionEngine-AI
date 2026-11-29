@echo off
cd /d "%~dp0"
if exist ".venv\Scripts\python.exe" (
  ".venv\Scripts\python.exe" blender_bridge.py
) else (
  python blender_bridge.py
)
if errorlevel 1 echo Falha no teste. Verifique a instalacao do Blender.
pause
