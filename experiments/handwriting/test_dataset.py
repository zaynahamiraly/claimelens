# File purpose: Checks label verification, writer separation, and refusal to train from an insufficient dataset.

import importlib.util
from pathlib import Path
import pytest
import json
import subprocess
import sys

spec = importlib.util.spec_from_file_location("handwriting_dataset", Path(__file__).with_name("dataset.py"))
dataset = importlib.util.module_from_spec(spec)
spec.loader.exec_module(dataset)


def rows(count=10):
    return [dict(id=f"{i}-{field}", image="test.png", box=[0,0,10,10],
                 field=field, expected="Example", document_id=f"document-{i}",
                 writer_group=f"writer-{i}", crop_verified=True, label_verified=True)
            for i in range(count) for field in dataset.FIELDS]


def test_writer_groups_do_not_cross_splits():
    result = dataset.split_rows(rows())
    assert {row["split"] for row in result} == {"train", "validation", "test"}
    for group in {row["writer_group"] for row in result}:
        assert len({row["split"] for row in result if row["writer_group"] == group}) == 1


def test_small_dataset_cannot_be_presented_as_training_ready():
    with pytest.raises(ValueError, match="independent writer"):
        dataset.split_rows(rows(2))


def test_unverified_crops_are_blocked():
    values = rows()
    values[0]["crop_verified"] = False
    with pytest.raises(ValueError, match="Visually verify"):
        dataset.split_rows(values)


def test_identity_without_literal_transcription_is_not_training_ready():
    values = rows()
    values[0]["label_verified"] = False
    values[0]["expected"] = ""
    with pytest.raises(ValueError, match="transcription"):
        dataset.split_rows(values)


def test_audit_rejects_duplicate_photo_across_writers(tmp_path):
    from PIL import Image
    Image.new("RGB", (10,10)).save(tmp_path/"test.png")
    with pytest.raises(ValueError, match="Identical images"):
        dataset.audit(rows(2), tmp_path)


@pytest.mark.parametrize("extra", [[], ["--exploratory"]])
def test_training_refuses_tiny_dataset_before_loading_model(tmp_path, extra):
    from PIL import Image
    values = rows(2)
    for i in range(2):
        Image.new("RGB", (10,10), (i*100, 0, 0)).save(tmp_path/f"{i}.png")
    for row in values:
        row["image"] = row["id"].split("-")[0] + ".png"
    manifest = tmp_path/"manifest.json"
    manifest.write_text(json.dumps(values), encoding="utf-8")
    output = tmp_path/"model"
    result = subprocess.run([sys.executable, str(Path(__file__).with_name("train_lines.py")), str(manifest), str(output), *extra], capture_output=True, text=True)
    assert result.returncode == 2
    assert "independent writer" in result.stderr
    assert not output.exists()
