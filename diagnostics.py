import logging
from logging.handlers import RotatingFileHandler
from pathlib import Path
import os
BASE=Path(os.environ.get("LOCALAPPDATA",str(Path.home())))/"VisionEngine"
LOG_DIR=BASE/"logs"
LOG_DIR.mkdir(parents=True,exist_ok=True)
log=logging.getLogger("visionengine")
log.setLevel(logging.INFO)
if not log.handlers:
    handler=RotatingFileHandler(LOG_DIR/"visionengine.log",maxBytes=2000000,backupCount=3,encoding="utf-8")
    handler.setFormatter(logging.Formatter("%(asctime)s %(levelname)s %(message)s"))
    log.addHandler(handler)
