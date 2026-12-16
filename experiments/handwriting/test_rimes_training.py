# File purpose: Checks that public samples retain their original images, text labels, and train/test partitions.

import importlib.util
from io import BytesIO
from pathlib import Path
import zipfile
import pytest

spec = importlib.util.spec_from_file_location("public_rimes", Path(__file__).with_name("rimes_training.py"))
rimes = importlib.util.module_from_spec(spec)
spec.loader.exec_module(rimes)


def fixture(tmp_path):
    from PIL import Image
    rows = []
    target = tmp_path/"official.zip"
    with zipfile.ZipFile(target,"w") as archive:
        for i,(split,name) in enumerate([("train","TrainLines"),("validation","ValidationLines"),("test","TestLines")]):
            identifier = f"train2011-{i}_000001"
            stream = BytesIO()
            Image.new("RGB",(10,5),(i*70,0,0)).save(stream,"JPEG")
            content = stream.getvalue()
            (tmp_path/f"{identifier}.jpg").write_bytes(content)
            archive.writestr(f"RIMES-2011-Lines/Sets/{name}.txt",identifier)
            archive.writestr(f"RIMES-2011-Lines/Images/{identifier}.jpg",content)
            archive.writestr(f"RIMES-2011-Lines/Transcriptions/{identifier}.txt","écriture".encode("utf-8"))
            rows.append(dict(id=identifier,image=f"{identifier}.jpg",box=[0,0,10,5],
                             document_id=f"train2011-{i}",split=split,expected="écriture",
                             field="handwriting_line",source="https://zenodo.org/records/10805048",license="CC-BY-NC-4.0"))
    return rows,target


def test_public_references_and_partitions_are_preserved(tmp_path):
    rows,archive=fixture(tmp_path)
    result=rimes.audit_public(rows,tmp_path,archive)
    assert result["split_counts"] == dict(train=1,validation=1,test=1)


@pytest.mark.parametrize("key,value,message", [
    ("split","test","incorrect official split"),
    ("expected","ecriture","Transcription differs"),
    ("license","unknown","provenance"),
    ("box",[0,0,8,5],"entire official"),
])
def test_modified_reference_or_split_is_rejected(tmp_path,key,value,message):
    rows,archive=fixture(tmp_path)
    rows[0][key]=value
    with pytest.raises(ValueError,match=message):
        rimes.audit_public(rows,tmp_path,archive)


def test_replaced_source_image_is_rejected(tmp_path):
    rows,archive=fixture(tmp_path)
    (tmp_path/rows[0]["image"]).write_bytes(b"replaced")
    with pytest.raises(ValueError,match="Image differs"):
        rimes.audit_public(rows,tmp_path,archive)
