# File purpose: Loads OCR before starting the API server so uploads can be processed when it is ready.

"""Start the mobile API after PaddleOCR models are ready."""

import argparse
import logging
import os

import uvicorn

from .ocr import _engine


# Warm up OCR models and then start the API on the requested address and port.
def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=os.getenv("PORT", "8000"))
    args = parser.parse_args()
    logging.basicConfig(level=logging.INFO)
    logging.getLogger("httpx").setLevel(logging.WARNING)
    logging.info("Loading PaddleOCR models before accepting uploads...")
    _engine()
    logging.info("PaddleOCR models are ready.")
    uvicorn.run("app.main:app", host=args.host, port=args.port)


if __name__ == "__main__":
    main()
