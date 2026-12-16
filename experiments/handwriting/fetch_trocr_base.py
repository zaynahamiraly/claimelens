# File purpose: Downloads the selected TrOCR model files and checks their expected hashes.

"""Download Microsoft's pinned safetensors checkpoint for local comparison."""
import argparse
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
from pathlib import Path
import time

import requests

MODEL = "microsoft/trocr-base-handwritten"


# Downloads the selected TrOCR model files and checks their expected hashes.
def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    root = args.destination.resolve()
    repo = Path(__file__).resolve().parents[2]
    if root == repo or repo in root.parents:
        parser.error("Download weights outside Git")
    root.mkdir(parents=True, exist_ok=True)
    if (root/"model.safetensors").exists():
        raise ValueError("Model exists; do not overwrite its configuration")
    marker = root/"download-source.json"
    if marker.exists():
        if json.loads(marker.read_text(encoding="utf-8")).get("model") != MODEL:
            raise ValueError("Download directory belongs to a different model")
    elif any(root.iterdir()):
        raise ValueError("Use a new directory; refusing to modify unrelated model files")
    else:
        marker.write_text(json.dumps(dict(model=MODEL)),encoding="utf-8")
    response = requests.get(f"https://huggingface.co/api/models/{MODEL}?blobs=true", timeout=30)
    response.raise_for_status()
    metadata = response.json()
    revision = metadata["sha"]
    files = {entry["rfilename"]: entry for entry in metadata["siblings"]}
    base = f"https://huggingface.co/{MODEL}/resolve/{revision}/"
    for name in ["config.json", "generation_config.json", "preprocessor_config.json",
                 "tokenizer_config.json", "special_tokens_map.json", "vocab.json", "merges.txt"]:
        r = requests.get(base+name+"?download=true",timeout=30)
        r.raise_for_status()
        if len(r.content) != files[name]["size"]:
            raise ValueError("Configuration file size mismatch")
        (root/name).write_bytes(r.content)
    entry = files["model.safetensors"]
    size = entry["size"]
    expected = entry["lfs"]["sha256"]
    target = root/"model.safetensors"
    if target.exists():
        raise ValueError("Model exists; do not overwrite")
    chunk_size = 64*1024*1024
    starts = list(range(0,size,chunk_size))

    # Download one model file and verify its expected hash before keeping it.
    def download(start):
        end = min(start+chunk_size,size)-1
        part = root/f"weights-{start}.part"
        if part.exists() and part.stat().st_size == end-start+1:
            return part
        for attempt in range(3):
            try:
                url = base+"model.safetensors?download=true&fresh="+str(time.time_ns())
                with requests.get(url, headers={"Range":f"bytes={start}-{end}"},stream=True,timeout=(20,40)) as r:
                    r.raise_for_status()
                    if r.status_code != 206 or r.headers.get("Content-Range") != f"bytes {start}-{end}/{size}":
                        raise ValueError("Server did not honour the exact byte range")
                    with part.open("wb") as output:
                        for chunk in r.iter_content(1024*1024):
                            output.write(chunk)
                if part.stat().st_size != end-start+1:
                    raise ValueError("Incomplete range")
                print(f"Verified range length: {start//chunk_size+1}/{len(starts)}",flush=True)
                return part
            except (requests.RequestException, ValueError):
                if attempt == 2:
                    raise
    with ThreadPoolExecutor(max_workers=4) as pool:
        parts = list(pool.map(download, starts))
    digest = hashlib.sha256()
    with (root/"model.partial").open("wb") as output:
        for part in parts:
            with part.open("rb") as source:
                while chunk := source.read(1024*1024):
                    digest.update(chunk)
                    output.write(chunk)
    if digest.hexdigest() != expected:
        raise ValueError("Publisher SHA256 mismatch")
    (root/"model.partial").rename(target)
    # Only delete the exact part files created under this download directory.
    for part in parts:
        part.unlink()
    (root/"provenance.json").write_text(json.dumps(dict(model=MODEL,revision=revision,size=size,sha256=expected),indent=2),encoding="utf-8")
    print("Checkpoint SHA256 verified; ready for local inference",flush=True)


if __name__ == "__main__":
    main()
