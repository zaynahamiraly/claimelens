# File purpose: Reads automatically located amount crops and records agreement or uncertainty.

"""Evaluate experimental whole-photo total localization and line recognition."""
import argparse
import json
from pathlib import Path
import time

from amount_regions import numeric_proposal,decide_readings
from score_report import field_value


# Reads automatically located amount crops and records agreement or uncertainty.
def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("regions",type=Path)
    parser.add_argument("output",type=Path)
    parser.add_argument("--model",required=True)
    args=parser.parse_args()
    if args.output.exists():
        parser.error("Use a new private report path")
    rows=json.loads((args.regions/"line-manifest.json").read_text(encoding="utf-8"))
    photos=json.loads((args.regions/"localization.json").read_text(encoding="utf-8"))
    import torch
    from PIL import Image,ImageOps
    from transformers import TrOCRProcessor,VisionEncoderDecoderModel
    torch.set_num_threads(4)
    processor=TrOCRProcessor.from_pretrained(args.model)
    model=VisionEncoderDecoderModel.from_pretrained(args.model,use_safetensors=True,torch_dtype=torch.float32)
    model.eval()
    results=[]
    for row in rows:
        with Image.open(row["image"]) as source:
            image=source.convert("RGB")
        for variant,pixels in [("original",image),("contrast",ImageOps.autocontrast(ImageOps.grayscale(image)).convert("RGB"))]:
            start=time.monotonic()
            inputs=processor(images=pixels,return_tensors="pt").pixel_values
            with torch.inference_mode():
                ids=model.generate(inputs,max_new_tokens=64,num_beams=3)
            text=processor.batch_decode(ids,skip_special_tokens=True)[0]
            amount=numeric_proposal(text)
            results.append(dict(photo=row["photo"],region_kind=row.get("region_kind","line"),variant=variant,text=text,
                                amount=str(amount) if amount is not None else None,
                                seconds=round(time.monotonic()-start,2)))
            print(json.dumps(dict(photo=row["photo"],variant=variant,has_numeric_candidate=amount is not None)),flush=True)
    summary=dict(positive_photos=0,negative_photos=0,correct_proposals=0,incorrect_proposals=0,false_positive_photos=0,abstentions=0,
                 correct_review_only_candidates=0,incorrect_review_only_candidates=0,false_positive_review_only_candidates=0)
    for photo in photos:
        readings=[row["amount"] for row in results if row["photo"]==photo["photo"] and row["amount"] is not None]
        # Agreement is an experimental gate, not a calibrated probability.
        decision=decide_readings(readings)
        proposal=decision["proposal"]
        reference=field_value("total",photo["expected"]) if photo["expected"] is not None else None
        photo.update(decision)
        if reference is None:
            summary["negative_photos"]+=1
            summary["false_positive_photos"]+=int(proposal is not None)
            summary["false_positive_review_only_candidates"]+=int(proposal is None and decision["review_candidate"] is not None)
        else:
            summary["positive_photos"]+=1
            summary["correct_proposals"]+=int(proposal is not None and field_value("total",proposal)==reference)
            summary["incorrect_proposals"]+=int(proposal is not None and field_value("total",proposal)!=reference)
            summary["abstentions"]+=int(proposal is None)
            if proposal is None and decision["review_candidate"] is not None:
                candidate=field_value("total",decision["review_candidate"])
                summary["correct_review_only_candidates"]+=int(candidate==reference)
                summary["incorrect_review_only_candidates"]+=int(candidate!=reference)
    report=dict(manual_crops=False,model=args.model,summary=summary,photos=photos,readings=results,production_enabled=False)
    with args.output.open("x",encoding="utf-8") as target:
        json.dump(report,target,indent=2)
    print(json.dumps(summary,indent=2))


if __name__=="__main__":
    main()
