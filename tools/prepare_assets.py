"""Stage compatible GLB files locally; never publish unverified assets."""
import argparse
import json
import shutil
import zipfile
from pathlib import Path
from catalog_assets import inspect

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("archive", type=Path)
    parser.add_argument("--output", type=Path, default=Path("godot/assets3d/local"))
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    report = []
    with zipfile.ZipFile(args.archive) as archive:
        for item in archive.infolist():
            if not item.filename.lower().endswith(".glb"):
                continue
            try:
                if item.file_size > 100 * 1024 * 1024:
                    raise ValueError("Model exceeds 100 MB limit")
                with archive.open(item) as stream:
                    info = inspect(stream)
                if info["conversion_needed"]:
                    report.append({"name": item.filename, "status": "conversion required", **info})
                    continue
                name = Path(item.filename.replace("\\", "/")).name
                target = args.output / name
                if target.exists():
                    report.append({"name": item.filename, "status": "already exists"})
                    continue
                with archive.open(item) as source, target.open("xb") as dest:
                    shutil.copyfileobj(source, dest)
                report.append({"name": item.filename, "status": "staged", **info})
            except Exception as error:
                report.append({"name": item.filename, "status": "error", "error": str(error)})
    (args.output / "catalog.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(json.dumps({s: sum(r["status"] == s for r in report) for s in sorted({r["status"] for r in report})}, indent=2))

if __name__ == "__main__":
    main()
