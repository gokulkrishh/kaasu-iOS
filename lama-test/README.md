# Trying two repair models on made-up cards

For the Mac, once, and never part of the app. This folder is taken out again before anything here is merged.

It answers one question: on a card with a real photograph, is the place where the number was filled well enough by LaMa, or by the much smaller MI-GAN? Flat pictures and patterns no longer need a model (`EdgeRepair`, `PatternRepair`).

## The rules

- Everything stays in `~/Library/Caches/kaasu-model-test`, outside the repo. The weights are never committed.
- The weights are loaded as data only: ONNX files, read by onnxruntime. No `.pt`, `.ckpt` or `.pkl`, no `torch.load`, and no script from the model's own repo.
- No picture is sent anywhere. After the downloads, nothing needs the network.
- Only the pictures in this folder. They are made up, and wiped already. Never the owner's cards.
- If a checksum doesn't match, stop and report it.

## What is downloaded

| What | From | Size | Licence |
|---|---|---|---|
| LaMa | https://huggingface.co/Carve/LaMa-ONNX/resolve/main/lama_fp32.onnx | 208 MB | Apache 2.0 |
| MI-GAN | https://huggingface.co/andraniksargsyan/migan/resolve/1538c135034b8cfe7a8472f34d09c8a5a45b17a7/migan_pipeline_v2.onnx | 28.1 MB | MIT |
| onnxruntime 1.32.0 | PyPI, needs Python 3.11 or later and macOS 14 | about 23 MB | MIT |
| numpy, pillow, protobuf, flatbuffers, packaging | PyPI | about 17 MB | BSD, MIT-CMU, BSD, Apache 2.0, Apache 2.0 or BSD |

SHA-256, which `run.py` checks before it opens a file:

- LaMa `1faef5301d78db7dda502fe59966957ec4b79dd64e16f03ed96913c7a4eb68d6`
- MI-GAN `6f1f3530a1a2324b19752018ce756088b07973cda8d7d890034ace5c8a48c40b`

Both sums and sizes are from the models' pages on Hugging Face.

## The commands

One at a time, from the root of this checkout.

```sh
mkdir -p ~/Library/Caches/kaasu-model-test
python3 --version
python3 -m venv ~/Library/Caches/kaasu-model-test/venv
~/Library/Caches/kaasu-model-test/venv/bin/pip install --only-binary :all: onnxruntime==1.32.0 numpy pillow
curl -fL -o ~/Library/Caches/kaasu-model-test/lama_fp32.onnx https://huggingface.co/Carve/LaMa-ONNX/resolve/main/lama_fp32.onnx
curl -fL -o ~/Library/Caches/kaasu-model-test/migan_pipeline_v2.onnx https://huggingface.co/andraniksargsyan/migan/resolve/1538c135034b8cfe7a8472f34d09c8a5a45b17a7/migan_pipeline_v2.onnx
~/Library/Caches/kaasu-model-test/venv/bin/python lama-test/run.py lama ~/Library/Caches/kaasu-model-test/lama_fp32.onnx lama-test ~/Library/Caches/kaasu-model-test/out
~/Library/Caches/kaasu-model-test/venv/bin/python lama-test/run.py migan ~/Library/Caches/kaasu-model-test/migan_pipeline_v2.onnx lama-test ~/Library/Caches/kaasu-model-test/out
```

If `python3` is older than 3.11, use a newer one that is already installed, such as `python3.13`. If there is none, stop and say so.

## What to send back

From `~/Library/Caches/kaasu-model-test/out` to `lama-out/` on `claude/shots-egqr1m`: the eight pictures (`picture`, `rocket`, `coffee` and `pattern`, each `-lama.png` and `-migan.png`), `lama.json` and `migan.json`. The two files hold the size, the time to load, the middle time of three fills for each picture, and the most memory used. Add the Mac's chip and macOS version to the report. No judgement of the pictures is needed.

The times are for a Mac's processor. They compare the two models, and say little about an iPhone.

## The pictures

`picture` and `pattern` are the made-up cards from before. `rocket` is SpaceX's photo of a Falcon 9, in the public domain. `coffee` is by Rachel Michetti, CC0. Both came with scikit-image. The number's places are grey in all four, and each has a mask, white where the number was.
