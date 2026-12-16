# File purpose: Uses OCR word positions to locate possible total regions in sample photos.

"""Export automatically localized total lines from private full-photo samples."""
import argparse
import json
from pathlib import Path
import sys
import time

from amount_regions import locate,value_box


# Uses OCR word positions to locate possible total regions in sample photos.
def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("manifest",type=Path)
    parser.add_argument("output",type=Path)
    args=parser.parse_args()
    if args.output.exists():
        parser.error("Use a new private output directory")
    repo=Path(__file__).resolve().parents[2]
    if args.output.resolve() == repo or repo in args.output.resolve().parents:
        parser.error("Keep medical outputs outside Git")
    sys.path.insert(0,str(repo/"services/api"))
    from app.ocr import _engine
    import cv2
    import numpy as np
    from PIL import Image,ImageOps
    rows=json.loads(args.manifest.read_text(encoding="utf-8"))
    images={}
    for row in rows:
        path=(args.manifest.parent/row["image"]).resolve()
        images.setdefault(path,dict(expected=None,document_id=row["document_id"]))
        if row["field"]=="total" and row.get("label_verified"):
            images[path]["expected"]=row["expected"]
    model=_engine()
    report=[]
    line_manifest=[]
    args.output.mkdir(parents=True)
    for index,(path,reference) in enumerate(images.items()):
        start=time.monotonic()
        with Image.open(path) as source:
            image=ImageOps.exif_transpose(source).convert("RGB")
        results=list(model.predict(cv2.cvtColor(np.asarray(image),cv2.COLOR_RGB2BGR)))
        records=[]
        for result in results:
            for text,score,polygon in zip(result["rec_texts"],result["rec_scores"],result["rec_polys"],strict=True):
                records.append(dict(text=text,score=float(score),polygon=np.asarray(polygon).tolist()))
        regions=locate(records,*image.size)
        for region_id,box in enumerate(regions):
            target=args.output/f"photo-{index}-region-{region_id}.png"
            line=image.crop(box)
            line.save(target)
            line_manifest.append(dict(image=str(target),field="total",box=[0,0,box[2]-box[0],box[3]-box[1]],
                photo=index,region_kind="line",document_id=reference["document_id"],expected=reference["expected"]))
            value=value_box(line)
            if value:
                value_target=args.output/f"photo-{index}-value-{region_id}.png"
                line.crop(value).save(value_target)
                line_manifest.append(dict(image=str(value_target),field="total",box=[0,0,value[2]-value[0],value[3]-value[1]],
                    photo=index,region_kind="value",document_id=reference["document_id"],expected=reference["expected"]))
        report.append(dict(photo=index,**reference,regions=regions,records=records,seconds=round(time.monotonic()-start,2)))
        print(json.dumps(dict(photo=index,region_count=len(regions))),flush=True)
    (args.output/"localization.json").write_text(json.dumps(report,indent=2),encoding="utf-8")
    (args.output/"line-manifest.json").write_text(json.dumps(line_manifest,indent=2),encoding="utf-8")


if __name__=="__main__":
    main()
