# File purpose: Runs a handwriting model on labelled image crops and saves its readings and timing.

"""Evaluate manually isolated lines locally, without changing production OCR.

The manifest and output contain private document data: keep both outside Git.
"""
import argparse
import json
from pathlib import Path
import time


# Runs a handwriting model on labelled image crops and saves its readings and timing.
def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("manifest", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--model", default="microsoft/trocr-small-handwritten")
    parser.add_argument("--split", choices=["train", "validation", "test"])
    parser.add_argument("--precision", choices=["float32", "float16"], default="float32",
                        help="Explicit inference precision; record it when comparing models")
    args = parser.parse_args()
    if args.output.exists():
        parser.error("Choose a new private output file; existing reports are not overwritten.")
    rows = json.loads(args.manifest.read_text(encoding="utf-8"))
    if args.split:
        rows = [row for row in rows if row.get("split") == args.split]
    if not rows:
        parser.error("No samples to evaluate")
    import torch
    from PIL import Image, ImageOps
    from transformers import TrOCRProcessor, VisionEncoderDecoderModel

    torch.set_num_threads(4)
    processor = TrOCRProcessor.from_pretrained(args.model)
    local_safe = any(Path(args.model).glob("*.safetensors"))
    dtype = getattr(torch, args.precision)
    model = VisionEncoderDecoderModel.from_pretrained(args.model, use_safetensors=local_safe, torch_dtype=dtype)
    model.eval()
    report = []
    for index, row in enumerate(rows):
        path = args.manifest.parent / row["image"]
        with Image.open(path) as source:
            image = ImageOps.exif_transpose(source).convert("RGB")
            left, top, right, bottom = row["box"]
            if not (0 <= left < right <= image.width and 0 <= top < bottom <= image.height):
                raise ValueError(f"Invalid crop bounds for sample {index}")
            crop = image.crop((left, top, right, bottom))
        for variant, pixels in [("original", crop), ("contrast", ImageOps.autocontrast(ImageOps.grayscale(crop)).convert("RGB"))]:
            start = time.monotonic()
            inputs = processor(images=pixels, return_tensors="pt").pixel_values.to(dtype=dtype)
            with torch.inference_mode():
                ids = model.generate(inputs, max_new_tokens=64, num_beams=3)
            text = processor.batch_decode(ids, skip_special_tokens=True)[0]
            expected = row.get("expected")
            exact = text.strip().casefold() == expected.strip().casefold() if expected is not None else None
            report.append(dict(sample=index, field=row["field"], variant=variant,
                               text=text, expected=expected, exact=exact,
                               seconds=round(time.monotonic() - start, 2)))
            # Keep names and medical contents out of console output.
            print(f"sample={index} variant={variant} exact={exact}", flush=True)
    with args.output.open("x", encoding="utf-8") as target:
        json.dump(dict(model=args.model, precision=args.precision, manual_crops=True, results=report), target, indent=2)


if __name__ == "__main__":
    main()
