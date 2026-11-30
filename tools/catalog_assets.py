import argparse
import json
import struct
import zipfile
from pathlib import Path

BLOCKED = {"EXT_meshopt_compression", "KHR_draco_mesh_compression", "KHR_texture_basisu", "EXT_texture_webp"}

def inspect(stream):
    magic, version, total = struct.unpack("<4sII", stream.read(12))
    if magic != b"glTF" or version != 2:
        raise ValueError("Not GLB 2")
    size, kind = struct.unpack("<II", stream.read(8))
    if kind != 0x4E4F534A or size > 32 * 1024 * 1024 or size > total - 20:
        raise ValueError("Invalid JSON chunk")
    doc = json.loads(stream.read(size))
    extensions = set(doc.get("extensionsUsed", []))
    return {"extensions": sorted(extensions), "conversion_needed": sorted(extensions & BLOCKED),
            "meshes": len(doc.get("meshes", [])), "animations": len(doc.get("animations", [])), "skins": len(doc.get("skins", [])),
            "license": "unverified"}

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("archive", type=Path)
    args = parser.parse_args()
    results = []
    with zipfile.ZipFile(args.archive) as archive:
        for item in archive.infolist():
            if not item.filename.lower().endswith(".glb"):
                continue
            try:
                with archive.open(item) as stream:
                    results.append({"name": item.filename, "bytes": item.file_size, **inspect(stream)})
            except Exception as error:
                results.append({"name": item.filename, "error": str(error)})
    output = args.archive.parent / "visionengine_asset_catalog.json"
    output.write_text(json.dumps(results, indent=2, ensure_ascii=False), encoding="utf-8")
    print(f"{len(results)} models inspected; catalog: {output}")
    print(f"{sum(bool(r.get('conversion_needed')) for r in results)} require conversion")

if __name__ == "__main__":
    main()
