"""Summarize literal handwriting errors without printing document contents."""
import argparse
from collections import defaultdict
import json
from pathlib import Path
import unicodedata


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


def summarize(report):
    groups = defaultdict(lambda: dict(samples=0, exact=0, edits=0, characters=0, seconds=0))
    for row in report["results"]:
        if row.get("expected") is None:
            continue
        metrics = groups[row["field"]+"/"+row["variant"]]
        edits, length = character_errors(row["expected"], row["text"])
        metrics["samples"] += 1
        metrics["exact"] += int(row["expected"].strip().casefold() == row["text"].strip().casefold())
        metrics["edits"] += edits
        metrics["characters"] += length
        metrics["seconds"] += row["seconds"]
    return {name: dict(samples=value["samples"], exact_matches=value["exact"],
                       character_error_rate=value["edits"]/value["characters"] if value["characters"] else None,
                       mean_seconds=value["seconds"]/value["samples"])
            for name, value in groups.items()}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("report", type=Path)
    args = parser.parse_args()
    print(json.dumps(summarize(json.loads(args.report.read_text(encoding="utf-8"))),indent=2))


if __name__ == "__main__":
    main()
