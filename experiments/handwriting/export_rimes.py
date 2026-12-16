# File purpose: Prepares verified public RIMES line samples for a separate training experiment.

"""Prepare a bounded public line benchmark, preserving official RIMES splits."""
import argparse
import hashlib
from io import BytesIO
import json
from pathlib import Path
import re
import zipfile


# Prepares verified public RIMES line samples for a separate training experiment.
def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    parser.add_argument("destination", type=Path)
    parser.add_argument("--limit", type=int, default=32, help="Maximum samples per official split")
    args = parser.parse_args()
    root = args.destination.resolve()
    repo = Path(__file__).resolve().parents[2]
    if root == repo or repo in root.parents or root.exists() or args.limit < 1:
        parser.error("Use a new directory outside Git and a positive limit")
    from PIL import Image
    records = []
    memberships = {}
    counts = {}
    prefix = "RIMES-2011-Lines/"
    with zipfile.ZipFile(args.archive) as archive:
        names = set(archive.namelist())
        for split, filename in [("train", "TrainLines.txt"), ("validation", "ValidationLines.txt"), ("test", "TestLines.txt")]:
            ids = archive.read(prefix+"Sets/"+filename).decode("utf-8-sig").splitlines()
            for identifier in ids:
                if not re.fullmatch(r"(?:train|eval)2011-\d+_\d+", identifier):
                    raise ValueError("Unexpected sample identifier")
                document = identifier.rsplit("_", 1)[0]
                previous = memberships.setdefault(document, split)
                if previous != split:
                    raise ValueError("Document overlaps official splits")
            selected = sorted(ids, key=lambda value: hashlib.sha256(value.encode()).hexdigest())[:args.limit]
            count = 0
            for identifier in selected:
                image_name = prefix+"Images/"+identifier+".jpg"
                text_name = prefix+"Transcriptions/"+identifier+".txt"
                if image_name not in names or text_name not in names:
                    continue
                text = archive.read(text_name).decode("utf-8-sig").strip()
                if not text:
                    continue
                content = archive.read(image_name)
                with Image.open(BytesIO(content)) as image:
                    width, height = image.size
                    if width*height > 25_000_000:
                        raise ValueError("Unexpected oversized line image")
                    image.verify()
                target = root/split/(identifier+".jpg")
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(content)
                records.append(dict(id=identifier, image=str(target), field="handwriting_line",
                    box=[0,0,width,height], expected=text, split=split,
                    document_id=identifier.rsplit("_",1)[0],
                    source="https://zenodo.org/records/10805048", license="CC-BY-NC-4.0"))
                count += 1
            counts[split] = count
    root.mkdir(parents=True, exist_ok=True)
    (root/"manifest.json").write_text(json.dumps(records,indent=2,ensure_ascii=False),encoding="utf-8")
    print(json.dumps(dict(samples=counts, note="Official splits; writer IDs not supplied here. Public line benchmark, not a medical training manifest."),indent=2))


if __name__ == "__main__":
    main()
