# File purpose: Checks that public handwriting samples keep the original text labels and dataset partitions.

"""Validate public line training against the official archive's references."""
from collections import Counter
import hashlib
from io import BytesIO
import zipfile


# Check that public handwriting samples match their verified source labels and partitions.
def audit_public(rows, base, archive_path):
    from PIL import Image
    prefix = "RIMES-2011-Lines/"
    allowed = {}
    with zipfile.ZipFile(archive_path) as archive:
        for split, name in [("train", "TrainLines.txt"), ("validation", "ValidationLines.txt"), ("test", "TestLines.txt")]:
            for identifier in archive.read(prefix+"Sets/"+name).decode("utf-8-sig").splitlines():
                if identifier in allowed:
                    raise ValueError("Official split overlap")
                allowed[identifier] = split
        seen = set()
        documents = {}
        for row in rows:
            identifier = row["id"]
            if identifier in seen or allowed.get(identifier) != row.get("split"):
                raise ValueError("Duplicate sample or incorrect official split")
            seen.add(identifier)
            if row.get("source") != "https://zenodo.org/records/10805048" or row.get("license") != "CC-BY-NC-4.0" or row.get("field") != "handwriting_line":
                raise ValueError("Incorrect public dataset provenance")
            expected = archive.read(prefix+"Transcriptions/"+identifier+".txt").decode("utf-8-sig").strip()
            if not expected or expected != row.get("expected"):
                raise ValueError("Transcription differs from publisher reference")
            content = archive.read(prefix+"Images/"+identifier+".jpg")
            if hashlib.sha256(content).digest() != hashlib.sha256((base/row["image"]).read_bytes()).digest():
                raise ValueError("Image differs from publisher reference")
            with Image.open(BytesIO(content)) as image:
                if row.get("box") != [0,0,*image.size]:
                    raise ValueError("Use the entire official line image")
            document = identifier.rsplit("_",1)[0]
            if row.get("document_id") != document:
                raise ValueError("Incorrect source document identifier")
            if documents.setdefault(document,row["split"]) != row["split"]:
                raise ValueError("Source document crosses splits")
    counts = dict(Counter(row["split"] for row in rows))
    if set(counts) != {"train","validation","test"}:
        raise ValueError("All official partitions must be represented")
    return dict(lines=len(rows), source_documents=len(documents), split_counts=counts,
                source="RIMES 2011", license="CC-BY-NC-4.0",
                grouping="official document partitions; writer identities not asserted")
