# File purpose: Checks private handwriting labels and separates samples by writer for training and evaluation.

"""Audit private labelled line manifests and prepare leakage-safe splits."""
import argparse
from collections import Counter, defaultdict
import hashlib
import json
from pathlib import Path

FIELDS = {"patient_name", "date", "total"}


# Check that the labelled handwriting samples meet the dataset rules.
def audit(rows, base):
    from PIL import Image, ImageOps
    seen = set()
    source_groups = {}
    document_groups = {}
    for row in rows:
        if row["id"] in seen:
            raise ValueError("Duplicate sample ID")
        seen.add(row["id"])
        if row["field"] not in FIELDS:
            raise ValueError("Each sample requires a supported field")
        if row.get("label_verified") and not row.get("expected", "").strip():
            raise ValueError("A verified label requires a transcription")
        if not row.get("document_id") or not row.get("writer_group"):
            raise ValueError("Document and writer groups are required for leakage checks")
        group = row["writer_group"]
        document = row["document_id"]
        if document in document_groups and document_groups[document] != group:
            raise ValueError("Photos of the same document cannot have different writer groups")
        document_groups[document] = group
        path = base / row["image"]
        digest = hashlib.sha256(path.read_bytes()).hexdigest()
        if digest in source_groups and source_groups[digest] != group:
            raise ValueError("Identical images cannot have different writer groups")
        source_groups[digest] = group
        with Image.open(path) as source:
            image = ImageOps.exif_transpose(source)
            left, top, right, bottom = row["box"]
            if not (0 <= left < right <= image.width and 0 <= top < bottom <= image.height):
                raise ValueError("Crop outside the oriented image")
        if row.get("split") not in {None, "train", "validation", "test"}:
            raise ValueError("Unknown split")
    memberships = defaultdict(set)
    for row in rows:
        if row.get("split"):
            memberships[row["writer_group"]].add(row["split"])
    if any(len(splits) > 1 for splits in memberships.values()):
        raise ValueError("Writer leakage across splits")
    return dict(lines=len(rows), documents=len(document_groups),
                writer_groups=len(set(document_groups.values())),
                fields=dict(Counter(row["field"] for row in rows)),
                unreviewed_crops=sum(not row.get("crop_verified", False) for row in rows),
                unreviewed_labels=sum(not row.get("label_verified", False) for row in rows))


# Keep samples from the same writer together when splitting the dataset.
def split_rows(rows, minimum_groups=10):
    groups = sorted({row["writer_group"] for row in rows},
                    key=lambda group: hashlib.sha256(("claimlens-v1:" + group).encode()).hexdigest())
    if len(groups) < minimum_groups:
        raise ValueError(f"Need at least {minimum_groups} independent writer groups for this experiment; found {len(groups)}")
    if any(not row.get("crop_verified", False) or not row.get("label_verified", False) for row in rows):
        raise ValueError("Visually verify every crop and transcription before assigning training splits")
    count = max(1, len(groups) // 5)
    assignments = {group: "test" if i < count else "validation" if i < count*2 else "train"
                   for i, group in enumerate(groups)}
    result = [dict(row, split=assignments[row["writer_group"]]) for row in rows]
    for split in {"train", "validation", "test"}:
        fields = {row["field"] for row in result if row["split"] == split}
        if fields != FIELDS:
            raise ValueError(f"Split {split} lacks examples of every field; expand the dataset before training")
    return result


# Checks private handwriting labels and separates samples by writer for training and evaluation.
def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("manifest", type=Path)
    parser.add_argument("--split-output", type=Path)
    args = parser.parse_args()
    rows = json.loads(args.manifest.read_text(encoding="utf-8"))
    print(json.dumps(audit(rows, args.manifest.parent), indent=2))
    if args.split_output:
        result = split_rows(rows)
        # Resolve image paths when the output manifest lives in another folder.
        result = [dict(row, image=str((args.manifest.parent / row["image"]).resolve())) for row in result]
        with args.split_output.open("x", encoding="utf-8") as target:
            json.dump(result, target, indent=2)


if __name__ == "__main__":
    main()
