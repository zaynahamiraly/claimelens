# File purpose: Checks character error calculations and supported amount and date comparison rules.

from importlib.util import spec_from_file_location, module_from_spec
from pathlib import Path

spec = spec_from_file_location("handwriting_metrics", Path(__file__).with_name("score_report.py"))
metrics = module_from_spec(spec)
spec.loader.exec_module(metrics)


def test_cer_counts_insertions_deletions_and_substitutions():
    assert metrics.character_errors("500", "50") == (1,3)
    assert metrics.character_errors("500", "5000") == (1,3)
    assert metrics.character_errors("500", "5OO") == (2,3)


def test_unicode_accent_encodings_are_equivalent():
    assert metrics.character_errors("é", "e\u0301") == (0,1)


def test_aggregate_weights_by_characters_and_skips_unlabelled_rows():
    summary = metrics.summarize(dict(results=[
        dict(field="total",variant="original",expected="500",text="50",seconds=1),
        dict(field="total",variant="original",expected="1000",text="1000",seconds=3),
        dict(field="total",variant="original",expected=None,text="guess",seconds=9),
    ]))["total/original"]
    assert summary["samples"] == 2
    assert summary["exact_matches"] == 1
    assert summary["character_error_rate"] == 1/7
    assert summary["mean_seconds"] == 2


def test_date_formatting_can_match_without_inventing_digits():
    assert metrics.field_value("date", "20.03.26") == metrics.field_value("date", "20/03/2026")
    assert metrics.field_value("date", "Z0/03/26") is None
    assert metrics.field_value("date", "31/02/26") is None


def test_amount_formatting_does_not_repair_handwriting_characters():
    assert metrics.field_value("total", "Rs 1,300") == metrics.field_value("total", "1300.00")
    assert metrics.field_value("total", "5OO") is None
    assert metrics.field_value("total", "-500") is None
    assert metrics.field_value("total", "USD 500") is None
