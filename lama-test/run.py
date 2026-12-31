"""Fills the wiped places on the made-up cards with one model, and measures it.

usage: python run.py lama|migan <weights.onnx> <folder with the pictures> <folder for the results>

The weights are ONNX: a list of numbers and steps that onnxruntime reads as data. Nothing in them is run as code, and
nothing here goes on the network. The pictures are wiped before they get here; the wiped places are set to grey again
below, so a model can never see what was in them.
"""

import hashlib
import json
import resource
import statistics
import sys
import time
from pathlib import Path

import numpy as np
import onnxruntime
from PIL import Image

NAMES = ["picture", "rocket", "coffee", "pattern"]
SHA256 = {
    "lama": "1faef5301d78db7dda502fe59966957ec4b79dd64e16f03ed96913c7a4eb68d6",
    "migan": "6f1f3530a1a2324b19752018ce756088b07973cda8d7d890034ace5c8a48c40b",
}
SIZE = (990, 624)  # what kaasu keeps
RUNS = 3


def load(folder: Path, name: str):
    picture = Image.open(folder / f"{name}.png").convert("RGB").resize(SIZE, Image.LANCZOS)
    # Any pixel touched by a hole is a hole.
    mask = Image.open(folder / f"{name}-mask.png").convert("L").resize(SIZE, Image.BOX)
    holes = np.asarray(mask) > 0
    # Resizing rings a little beside the grey: two more pixels all round.
    for _ in range(2):
        grown = holes.copy()
        grown[1:] |= holes[:-1]
        grown[:-1] |= holes[1:]
        grown[:, 1:] |= holes[:, :-1]
        grown[:, :-1] |= holes[:, 1:]
        holes = grown
    pixels = np.asarray(picture).copy()
    pixels[holes] = 128
    return pixels, holes


def lama(session, pixels, holes):
    """The model takes 512 by 512 only: two overlapping squares as tall as the card, left first."""
    result = pixels.copy()
    left = holes.copy()
    side = SIZE[1]
    for x in (0, SIZE[0] - side):
        part = left[:, x : x + side]
        if not part.any():
            continue
        square = Image.fromarray(result[:, x : x + side]).resize((512, 512), Image.LANCZOS)
        gap = np.asarray(Image.fromarray((part * 255).astype(np.uint8)).resize((512, 512), Image.BOX)) > 0
        image = np.asarray(square).astype(np.float32) / 255
        image[gap] = 0
        feed = {"image": image.transpose(2, 0, 1)[None], "mask": gap.astype(np.float32)[None, None]}
        out = session.run(None, feed)[0][0].transpose(1, 2, 0)
        filled = Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).resize((side, side), Image.LANCZOS)
        # A hole that runs out of this square is kept for the next one, but for its first part.
        ready = part.copy()
        if x == 0:
            ready[:, side - 64 :] = False
        target = result[:, x : x + side]
        target[ready] = np.asarray(filled)[ready]
        left[:, x : x + side] &= ~ready
    return result


def migan(session, pixels, holes):
    """The published file cuts out the hole, resizes and blends by itself. 0 is the hole, 255 is kept."""
    feed = {
        "image": pixels.transpose(2, 0, 1)[None],
        "mask": np.where(holes, 0, 255).astype(np.uint8)[None, None],
    }
    out = session.run(None, feed)[0][0].transpose(1, 2, 0)
    result = pixels.copy()
    result[holes] = out[holes]
    return result


def main():
    kind, weights, source, target = sys.argv[1], Path(sys.argv[2]), Path(sys.argv[3]), Path(sys.argv[4])
    found = hashlib.sha256(weights.read_bytes()).hexdigest()
    if found != SHA256[kind] and "--any-weights" not in sys.argv:
        sys.exit(f"Not the expected file: sha256 {found}. Stop here and report it.")
    target.mkdir(parents=True, exist_ok=True)
    start = time.perf_counter()
    session = onnxruntime.InferenceSession(str(weights), providers=["CPUExecutionProvider"])
    facts = {
        "model": kind,
        "sha256": found,
        "megabytes": round(weights.stat().st_size / 1e6, 1),
        "onnxruntime": onnxruntime.__version__,
        "inputs": [[i.name, i.type, i.shape] for i in session.get_inputs()],
        "load_seconds": round(time.perf_counter() - start, 2),
        "seconds": {},
    }
    fill = {"lama": lama, "migan": migan}[kind]
    for name in NAMES:
        pixels, holes = load(source, name)
        times = []
        for _ in range(RUNS):
            start = time.perf_counter()
            result = fill(session, pixels, holes)
            times.append(time.perf_counter() - start)
        Image.fromarray(result).save(target / f"{name}-{kind}.png")
        facts["seconds"][name] = round(statistics.median(times), 2)
    most = resource.getrusage(resource.RUSAGE_SELF).ru_maxrss
    facts["most_memory_megabytes"] = round(most / (1e6 if sys.platform == "darwin" else 1e3))
    (target / f"{kind}.json").write_text(json.dumps(facts, indent=2) + "\n")
    print(json.dumps(facts, indent=2))


main()
