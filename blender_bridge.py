"""Local Blender integration; no external service required."""
import os
import shutil
import subprocess
from pathlib import Path
from diagnostics import log

def find_blender():
    candidates = [os.environ.get("VISIONENGINE_BLENDER"), shutil.which("blender")]
    for root in (os.environ.get("ProgramFiles"), os.environ.get("ProgramFiles(x86)")):
        if root:
            candidates.extend(str(p) for p in sorted((Path(root)/"Blender Foundation").glob("Blender */blender.exe"), reverse=True))
    for candidate in candidates:
        if candidate and Path(candidate).is_file():
            return str(Path(candidate).resolve())
    raise FileNotFoundError("Blender não encontrado. Instale Blender ou configure VISIONENGINE_BLENDER.")

def test_blender():
    executable = find_blender()
    result = subprocess.run([executable,"--background","--factory-startup","--python-exit-code","1","--python-expr","import bpy; print('VISIONENGINE_OK', bpy.app.version_string)"],capture_output=True,text=True,timeout=90)
    log.info("Blender test: %s",result.stdout[-2000:])
    if result.returncode or "VISIONENGINE_OK" not in result.stdout:
        log.error("Blender: %s",result.stderr[-2000:])
        raise RuntimeError("Falha no teste do Blender. Consulte os logs.")
    return next(line for line in result.stdout.splitlines() if line.startswith("VISIONENGINE_OK"))
if __name__ == "__main__":
    print(test_blender())
