# File purpose: Downloads the public RIMES archive and checks its expected file hash.

"""Fetch the official non-commercial research dataset outside the repository."""
import argparse
import hashlib
import json
from pathlib import Path
from urllib.request import urlopen
import zipfile

RECORD = "https://zenodo.org/api/records/10805048"


# Downloads the public RIMES archive and checks its expected file hash.
def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    destination = args.destination.resolve()
    repo = Path(__file__).resolve().parents[2]
    if destination == repo or repo in destination.parents:
        parser.error("Keep public datasets and private samples outside Git")
    with urlopen(RECORD, timeout=30) as response:
        metadata = json.load(response)
    if metadata["metadata"].get("license", {}).get("id") != "cc-by-nc-4.0":
        raise ValueError("Dataset terms changed: review the official record before downloading")
    entry = next(item for item in metadata["files"] if item["key"] == "RIMES-2011-Lines .zip")
    destination.mkdir(parents=True, exist_ok=True)
    target = destination/"rimes-2011-lines.zip"
    if target.exists():
        raise ValueError("Archive already exists; do not overwrite verified datasets")
    digest = hashlib.md5()  # Publisher-provided integrity check; not authentication.
    total = 0
    with urlopen(entry["links"]["self"], timeout=60) as source, target.with_suffix(".partial").open("xb") as output:
        while chunk := source.read(1024*1024):
            output.write(chunk)
            digest.update(chunk)
            total += len(chunk)
            if total % (20*1024*1024) == 0:
                print("Downloaded MB:", total//(1024*1024), flush=True)
    if total != entry["size"] or "md5:" + digest.hexdigest() != entry["checksum"]:
        raise ValueError("Archive size or checksum mismatch; partial file retained for inspection")
    target.with_suffix(".partial").rename(target)
    with zipfile.ZipFile(target) as archive:
        names = archive.namelist()
        if archive.testzip() is not None:
            raise ValueError("Archive integrity check failed")
    provenance = dict(record=RECORD, license="CC-BY-NC-4.0", checksum=entry["checksum"],
                      size=total, archive_members=len(names),
                      note="Non-commercial research only. Preserve official splits. Not medical handwriting accuracy evidence.")
    (destination/"provenance.json").write_text(json.dumps(provenance, indent=2), encoding="utf-8")
    (destination/"source-metadata.json").write_text(json.dumps(metadata, indent=2), encoding="utf-8")
    print(json.dumps(provenance, indent=2))
    print("Example archive paths:", names[:12])


if __name__ == "__main__":
    main()
