"""Dilbilgisi cümlelerini Kokoro (Apache 2.0) ile mp3'e seslendirir.

Kullanım:
  dart run tool/speech_texts.dart > texts.json
  python tool/speech_make.py texts.json <model klasörü>
Model: github.com/thewh1teagle/kokoro-onnx (model-files-v1.0)
Paketler: pip install kokoro-onnx lameenc
"""
import hashlib
import json
import pathlib
import sys

import lameenc
import numpy as np
from kokoro_onnx import Kokoro

texts = json.loads(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8"))
model = pathlib.Path(sys.argv[2])
k = Kokoro(str(model / "kokoro-v1.0.onnx"), str(model / "voices-v1.0.bin"))
root = pathlib.Path(__file__).resolve().parent.parent
names = {t: hashlib.sha1(t.encode("utf-8")).hexdigest()[:12] for t in texts}

for accent, voice, lang in (("us", "af_heart", "en-us"), ("uk", "bf_emma", "en-gb")):
    out = root / "assets" / "speech" / accent
    out.mkdir(parents=True, exist_ok=True)
    for old in out.glob("*.mp3"):
        if old.stem not in names.values():
            old.unlink()
    for text, name in names.items():
        path = out / f"{name}.mp3"
        if path.exists():
            continue
        samples, rate = k.create(text, voice=voice, speed=0.92, lang=lang)
        enc = lameenc.Encoder()
        enc.set_bit_rate(48)
        enc.set_in_sample_rate(rate)
        enc.set_channels(1)
        enc.set_quality(2)
        pcm = (np.clip(samples, -1, 1) * 32767).astype(np.int16).tobytes()
        path.write_bytes(bytes(enc.encode(pcm) + enc.flush()))
    print(accent, len(list(out.glob("*.mp3"))))

q = lambda s: '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("$", "\\$") + '"'
lines = "".join(f"  {q(t)}: '{n}',\n" for t, n in names.items())
(root / "lib" / "logic" / "recorded_speech.dart").write_text(
    "// tool/speech_make.py üretir; elle düzenleme.\n"
    "const recordedSpeech = <String, String>{\n" + lines + "};\n",
    encoding="utf-8",
)
