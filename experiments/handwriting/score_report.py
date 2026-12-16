# File purpose: Compares model readings with confirmed labels and reports field matches and character errors.

"""Summarize literal handwriting errors without printing document contents."""
import argparse
from collections import defaultdict
import json
from pathlib import Path
import unicodedata
from datetime import datetime
from decimal import Decimal
import re


# Normalize supported field formatting before comparing a reading with its reference.
def field_value(field, text):
    """Formatting equivalence only; never guess letters, digits or identities."""
    text = unicodedata.normalize("NFC", text).strip()
    if field == "date":
        for pattern in ["%d/%m/%y", "%d/%m/%Y", "%d.%m.%y", "%d.%m.%Y", "%d-%m-%y", "%d-%m-%Y", "%Y-%m-%d"]:
            try:
                return datetime.strptime(text, pattern).date().isoformat()
            except ValueError:
                pass
        return None
    if field == "total":
        match = re.fullmatch(r"(?:(?:Rs\.?|MUR)\s*)?(\d+(?:,\d{3})*(?:\.\d{1,2})?)", text, re.I)
        return Decimal(match[1].replace(",", "")) if match else None
    return " ".join(text.casefold().split())


# Count inserted, deleted, and changed characters between the reading and reference.
def character_errors(expected, predicted):
    expected = unicodedata.normalize("NFC", expected)
    predicted = unicodedata.normalize("NFC", predicted)
    previous = list(range(len(predicted)+1))
    for i, left in enumerate(expected, 1):
        current = [i]
        for j, right in enumerate(predicted, 1):
            current.append(min(current[-1]+1, previous[j]+1, previous[j-1]+(left != right)))
        previous = current
    return previous[-1], len(expected)


# Calculate field matches and character error rates from the saved model readings.
def summarize(report):
    groups = defaultdict(lambda: dict(samples=0, exact=0, normalized=0, edits=0, characters=0, seconds=0))
    for row in report["results"]:
        if row.get("expected") is None:
            continue
        metrics = groups[row["field"]+"/"+row["variant"]]
        edits, length = character_errors(row["expected"], row["text"])
        metrics["samples"] += 1
        metrics["exact"] += int(row["expected"].strip().casefold() == row["text"].strip().casefold())
        reference = field_value(row["field"], row["expected"])
        prediction = field_value(row["field"], row["text"])
        metrics["normalized"] += int(reference is not None and prediction is not None and reference == prediction)
        metrics["edits"] += edits
        metrics["characters"] += length
        metrics["seconds"] += row["seconds"]
    return {name: dict(samples=value["samples"], exact_matches=value["exact"],
                       normalized_field_matches=value["normalized"],
                       character_error_rate=value["edits"]/value["characters"] if value["characters"] else None,
                       mean_seconds=value["seconds"]/value["samples"])
            for name, value in groups.items()}


# Compares model readings with confirmed labels and reports field matches and character errors.
def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("report", type=Path)
    args = parser.parse_args()
    print(json.dumps(summarize(json.loads(args.report.read_text(encoding="utf-8"))),indent=2))


if __name__ == "__main__":
    main()
