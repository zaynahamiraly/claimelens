# File purpose: Checks total region geometry and prevents uncertain amount readings from becoming confirmed values.

from amount_regions import bounds,locate,numeric_proposal,value_box,decide_readings


def row(text,box):
    x0,y0,x1,y1=box
    return dict(text=text,polygon=[[x0,y0],[x1,y0],[x1,y1],[x0,y1]])


def test_total_joins_same_row_but_not_unrelated_medication_line():
    boxes=locate([row("Total",[20,100,80,120]),row("Rs 500",[100,101,180,121]),row("300 mg",[100,150,180,170])],200,200)
    assert len(boxes)==1
    assert boxes[0][0] < 20 and boxes[0][2] > 180
    assert boxes[0][3] < 150


def test_prescription_without_total_and_lab_tax_labels_abstain():
    assert locate([row("300 mg",[0,10,70,30]),row("Age: 50",[0,50,70,70])],100,100)==[]
    assert locate([row("Subtotal",[0,10,70,30]),row("Total protein",[0,50,90,70]),row("Total VAT",[0,75,90,95])],100,100)==[]


def test_regions_are_clipped_and_invalid_geometry_is_rejected():
    assert locate([row("Total 500",[0,0,100,20])],100,100)==[[0,0,100,25]]
    assert bounds([[float('nan'),0],[1,0],[1,1],[0,1]],100,100) is None
    assert bounds([[0,0]],100,100) is None


def test_proposal_parser_does_not_repair_or_reverse_a_sign():
    assert str(numeric_proposal("Total Rs 500"))=="500"
    assert numeric_proposal("Total Rs So0") is None
    assert numeric_proposal("Total: -500") is None
    assert numeric_proposal("Total cholesterol 5.2") is None


def test_value_separator_keeps_wide_right_hand_group():
    from PIL import Image,ImageDraw
    image=Image.new("RGB",(300,50),"white")
    draw=ImageDraw.Draw(image)
    draw.rectangle((10,15,110,40),fill="black")
    draw.rectangle((170,15,280,40),fill="black")
    box=value_box(image)
    assert box is not None and 110<box[0]<175 and box[2]==300


def test_value_separator_does_not_select_narrow_trailing_digit():
    from PIL import Image,ImageDraw
    image=Image.new("RGB",(300,70),"white")
    draw=ImageDraw.Draw(image)
    draw.rectangle((10,15,205,50),fill="black")
    draw.rectangle((260,15,290,50),fill="black")
    assert value_box(image) is None


def test_one_reading_is_review_only_and_conflicts_never_become_proposals():
    assert decide_readings(["500"])["proposal"] is None
    assert decide_readings(["500"])["review_candidate"]=="500.00"
    assert decide_readings(["500","50"])["review_candidate"] is None


def test_agreement_handles_decimal_formatting_and_still_requires_review():
    decision=decide_readings(["500","500.00"])
    assert decision["proposal"]=="500.00"
    assert decision["status"]=="agreement_requires_review"
