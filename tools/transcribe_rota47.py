"""Run locally: pip install faster-whisper; python tools/transcribe_rota47.py"""
import json
from pathlib import Path
from faster_whisper import WhisperModel

root = Path(__file__).resolve().parents[1]
audio = root / "godot/world3d/audio"
model = WhisperModel("base", device="cpu", compute_type="int8")
result = {}
for clip in sorted(audio.glob("*.mp3")):
    segments, _ = model.transcribe(str(clip), language="pt", word_timestamps=True, vad_filter=False)
    result[clip.stem] = [
        {"start": s.start, "end": s.end, "text": s.text,
         "words": [{"start": w.start, "end": w.end, "text": w.word} for w in (s.words or [])]}
        for s in segments
    ]
    print("Transcribed:", clip.name, flush=True)
target = root / "rota47_transcricao.json"
target.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
print(target)
