# File purpose: Trains an experimental handwriting model only after the dataset passes its checks.

"""Local experimental fine-tuning; requires reviewed, independent data splits."""
import argparse
import json
from pathlib import Path
import random
from collections import Counter

from dataset import FIELDS, audit


# Trains an experimental handwriting model only after the dataset passes its checks.
def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("manifest", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--model", default="microsoft/trocr-small-handwritten")
    parser.add_argument("--epochs", type=int, choices=range(1, 11), default=3)
    parser.add_argument("--exploratory", action="store_true", help="Tiny-data experiment only; never evidence of deployment readiness")
    parser.add_argument("--rimes-archive", type=Path, help="Validate public line data against the official RIMES archive")
    args = parser.parse_args()
    rows = json.loads(args.manifest.read_text(encoding="utf-8"))
    if args.rimes_archive:
        from rimes_training import audit_public
        summary = audit_public(rows, args.manifest.parent, args.rimes_archive)
    else:
        summary = audit(rows, args.manifest.parent)
        minimum = 3 if args.exploratory else 10
        if summary["writer_groups"] < minimum or summary["unreviewed_crops"] or summary["unreviewed_labels"]:
            parser.error(f"Need at least {minimum} independent writer groups and visually verified crops/transcriptions. This is an experimental guard, not an accuracy guarantee.")
        for split in ["train", "validation", "test"]:
            available = {row["field"] for row in rows if row.get("split") == split}
            if not available or (not args.exploratory and available != FIELDS):
                parser.error("Each split must contain every field type")
    if args.output.exists():
        parser.error("Use a new private output directory")

    import torch
    from PIL import Image, ImageOps
    from transformers import TrOCRProcessor, VisionEncoderDecoderModel

    torch.set_num_threads(4)
    torch.manual_seed(42)
    random.seed(42)
    processor = TrOCRProcessor.from_pretrained(args.model)
    local_safe = any(Path(args.model).glob("*.safetensors"))
    model = VisionEncoderDecoderModel.from_pretrained(args.model, use_safetensors=local_safe)
    model.config.pad_token_id = processor.tokenizer.pad_token_id
    model.config.decoder_start_token_id = (
        model.generation_config.decoder_start_token_id
        if model.generation_config.decoder_start_token_id is not None
        else processor.tokenizer.cls_token_id
    )
    optimizer = torch.optim.AdamW(model.parameters(), lr=5e-6)

    # Load and prepare the image crops and their text labels for this training batch.
    def inputs(row):
        with Image.open(args.manifest.parent / row["image"]) as source:
            crop = ImageOps.exif_transpose(source).convert("RGB").crop(row["box"])
        pixels = processor(images=crop, return_tensors="pt").pixel_values
        labels = processor.tokenizer(row["expected"], return_tensors="pt").input_ids
        if labels.shape[1] > 64:
            raise ValueError("Line exceeds label token limit; split it before training")
        return pixels, labels

    train = [row for row in rows if row["split"] == "train"]
    validation = [row for row in rows if row["split"] == "validation"]
    # Test samples are audited but never loaded for training or model selection.
    args.output.mkdir(parents=True)
    history = []
    best = float("inf")
    for epoch in range(args.epochs):
        model.train()
        random.shuffle(train)
        total = 0
        for step, row in enumerate(train, 1):
            pixels, labels = inputs(row)
            optimizer.zero_grad(set_to_none=True)
            loss = model(pixel_values=pixels, labels=labels).loss
            if not torch.isfinite(loss):
                raise ValueError("Training produced non-finite loss")
            loss.backward()
            torch.nn.utils.clip_grad_norm_(model.parameters(), 1)
            optimizer.step()
            total += loss.item()
            if step % 16 == 0:
                print(json.dumps(dict(epoch=epoch+1, step=step, training_lines=len(train))),flush=True)
        model.eval()
        with torch.inference_mode():
            losses = [model(pixel_values=pixels, labels=labels).loss.item()
                      for pixels, labels in (inputs(row) for row in validation)]
        val_loss = sum(losses) / len(losses)
        history.append(dict(epoch=epoch+1, train_loss=total/len(train), validation_loss=val_loss))
        print(json.dumps(history[-1]), flush=True)
        if val_loss < best:
            best = val_loss
            model.save_pretrained(args.output/"best", safe_serialization=True)
            processor.save_pretrained(args.output/"best")
        (args.output/"training-summary.json").write_text(json.dumps(dict(base_model=args.model, seed=42, dataset=summary, history=history, exploratory=args.exploratory, deployment_ready=False, deployed=False,
             split_fields={s: dict(Counter(row['field'] for row in rows if row['split']==s)) for s in ['train','validation','test']}), indent=2), encoding="utf-8")


if __name__ == "__main__":
    main()
