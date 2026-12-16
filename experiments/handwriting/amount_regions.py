# File purpose: Finds possible total lines and compares amount readings; this is an experiment, not the live OCR pipeline.

"""Experimental, geometry-based total-line localization; no production hooks."""
import re
import math

ANCHOR = re.compile(r"^\s*(?:(?:grand|sum)\s+)?total\b", re.I)
EXCLUDED = re.compile(r"\b(?:cholesterol|protein|bilirubin|tax|vat|subtotal)\b", re.I)


# Check and clip a proposed image rectangle to the page dimensions.
def bounds(polygon, width, height):
    if not polygon or len(polygon) != 4:
        return None
    try:
        xs, ys = zip(*polygon)
        if not all(math.isfinite(float(n)) for n in xs+ys):
            return None
        x0, y0 = max(0,int(min(xs))), max(0,int(min(ys)))
        x1, y1 = min(width,int(max(xs))+1), min(height,int(max(ys))+1)
    except (TypeError, ValueError):
        return None
    return (x0,y0,x1,y1) if x0 < x1 and y0 < y1 else None


# Find OCR lines near supported total labels and propose image crop regions.
def locate(records, width, height):
    candidates = []
    boxes = [(row,bounds(row.get("polygon"),width,height)) for row in records]
    for row, box in boxes:
        text = row.get("text", "")
        if not box or not ANCHOR.search(text) or EXCLUDED.search(text):
            continue
        x0,y0,x1,y1 = box
        center = (y0+y1)/2
        # Join detached currency/value boxes on the same row, never another row.
        adjacent = [other for _,other in boxes if other and other[0] >= x1
                    and abs((other[1]+other[3])/2-center) <= max(6,(y1-y0)*0.6)]
        if adjacent:
            x1 = max([x1]+[other[2] for other in adjacent])
            y0 = min([y0]+[other[1] for other in adjacent])
            y1 = max([y1]+[other[3] for other in adjacent])
        pad = max(4,int((y1-y0)*0.15))
        crop = [max(0,x0-pad),max(0,y0-pad),min(width,x1+pad),min(height,y1+pad)]
        if crop not in candidates:
            candidates.append(crop)
    return candidates[:3]


# Accept a readable amount without inventing replacement digits.
def numeric_proposal(text):
    """Strict numeric proposal only; never infer a currency or fix S/O digits."""
    from score_report import field_value
    match = re.fullmatch(r"\s*(?:(?:grand|sum)\s+)?total\s*[:=]?\s*(.+)",text,re.I)
    return field_value("total",match[1] if match else text)


# Narrow a total-line region to the likely amount on its right side.
def value_box(image):
    """Separate label/value at a large blank gap, without reading an answer."""
    import cv2
    import numpy as np
    gray=np.asarray(image.convert("L"))
    _,mask=cv2.threshold(gray,0,255,cv2.THRESH_BINARY_INV+cv2.THRESH_OTSU)
    height,width=mask.shape
    count,labels,stats,_=cv2.connectedComponentsWithStats(mask,8)
    for label in range(1,count):
        _,_,w,h,_=stats[label]
        if w>width*0.45 and h<height*0.12:
            mask[labels==label]=0 # Ignore long ruling lines for gap detection.
    occupied=(mask>0).sum(axis=0)>=2
    gaps=[]
    start=None
    for x in range(width+1):
        empty=x<width and not occupied[x]
        if empty and start is None:
            start=x
        elif not empty and start is not None:
            if start>width*0.25 and width-x>=max(width*0.25,height*1.4) and x-start>=max(3,height*0.08):
                gaps.append((x-start,x))
            start=None
    if not gaps:
        return None
    _,end=max(gaps)
    return [max(0,end-4),0,width,height]


# Keep uncertain or conflicting amount readings for review instead of treating them as confirmed.
def decide_readings(readings):
    """Separate uncorroborated readings from agreement; neither is approval."""
    from score_report import field_value
    values=[field_value("total",str(value)) for value in readings if value is not None]
    values=[value for value in values if value is not None]
    if not values:
        return dict(proposal=None,review_candidate=None,status="no_numeric_reading")
    if len(set(values))!=1:
        return dict(proposal=None,review_candidate=None,status="conflicting_readings")
    value=format(values[0],".2f")
    if len(values)<2:
        return dict(proposal=None,review_candidate=value,status="single_numeric_reading")
    return dict(proposal=value,review_candidate=value,status="agreement_requires_review")
