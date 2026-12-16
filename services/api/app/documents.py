# File purpose: Stores encrypted documents locally and checks permission or a signed link before download.

"""Private local document storage for the no-billing development setup."""

from __future__ import annotations

import base64
import hashlib
import hmac
import json
import os
from pathlib import Path
import secrets
from threading import Lock
import time
from urllib.parse import urlencode, quote

from fastapi import APIRouter, HTTPException
from fastapi.responses import Response
from cryptography.fernet import Fernet, InvalidToken

from .config import get_settings

_key_lock = Lock()
router = APIRouter(prefix="/documents", tags=["documents"])


# Local storage that protects document bytes and keeps their metadata.
class LocalDocuments:
    # Keep the settings and connections needed by this object.
    def __init__(self, root: str | Path, public_api_url: str):
        self.root = Path(root).resolve()
        self.public_api_url = public_api_url.rstrip("/")

    # Find the local file path while keeping it inside the storage folder.
    def file(self, path: str) -> Path:
        # Storage paths are constructed by the API as uid/claim-id/random-name.
        parts = path.split("/")
        if len(parts) != 3 or any(
            p in {"", ".", ".."} or "\\" in p or ":" in p for p in parts
        ):
            raise HTTPException(403, "Invalid document link.")
        base = (self.root / "files").resolve()
        target = base.joinpath(*parts).resolve()
        if not target.is_relative_to(base):
            raise HTTPException(403, "Invalid document link.")
        return target

    # Find the metadata path for this stored document.
    def _metadata(self, path: str) -> Path:
        return (
            self.root
            / "metadata"
            / (hashlib.sha256(path.encode()).hexdigest() + ".json")
        )

    # Build the encryption tool used to protect stored document bytes.
    def _cipher(self):
        key = os.getenv("DOCUMENT_ENCRYPTION_KEY")
        if key:
            return Fernet(key.encode())
        with _key_lock:
            self.root.mkdir(parents=True, exist_ok=True)
            path = self.root / ".encryption-key"
            try:
                descriptor = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
            except FileExistsError:
                pass
            else:
                with os.fdopen(descriptor, "wb") as stream:
                    stream.write(Fernet.generate_key())
            return Fernet(path.read_bytes())

    # Load or create the private key used to sign document links.
    def _key(self) -> bytes:
        with _key_lock:
            self.root.mkdir(parents=True, exist_ok=True)
            key_path = self.root / ".signing-key"
            if not key_path.exists():
                descriptor = os.open(
                    key_path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600
                )
                with os.fdopen(descriptor, "wb") as stream:
                    stream.write(secrets.token_bytes(32))
            return key_path.read_bytes()

    # Save document bytes and their metadata in the configured document store.
    def upload(self, path: str, content: bytes, content_type: str):
        target = self.file(path)
        target.parent.mkdir(parents=True, exist_ok=True)
        encrypted = self._cipher().encrypt(content)
        with target.open("xb") as stream:
            stream.write(encrypted)
        metadata = self._metadata(path)
        metadata.parent.mkdir(parents=True, exist_ok=True)
        try:
            metadata.write_text(
                json.dumps({"content_type": content_type, "encrypted": True}),
                encoding="utf-8",
            )
        except Exception:
            target.unlink(missing_ok=True)
            raise

    # Read and decrypt this document from the local store.
    def download(self, path: str) -> bytes:
        target = self.file(path)
        if not target.is_file():
            raise HTTPException(404, "Document not found on this API server.")
        content = target.read_bytes()
        metadata = json.loads(self._metadata(path).read_text(encoding="utf-8"))
        if metadata.get("encrypted"):
            try:
                return self._cipher().decrypt(content)
            except InvalidToken:
                raise HTTPException(
                    503,
                    "The document cannot be decrypted. Contact your administrator to check the storage key.",
                )
        return content

    # Delete this stored document and its metadata.
    def delete(self, path: str):
        self.file(path).unlink(missing_ok=True)
        self._metadata(path).unlink(missing_ok=True)

    # Sign the document path and expiry so a link cannot be silently changed.
    def _signature(self, path: str, expires: int) -> str:
        return hmac.new(
            self._key(), f"{path}\n{expires}".encode(), hashlib.sha256
        ).hexdigest()

    # Create a temporary download link for a stored document.
    def signed_url(self, path: str, expires_in: int = 300) -> str:
        self.file(path)
        expires = int(time.time()) + min(300, max(1, expires_in))
        encoded = base64.urlsafe_b64encode(path.encode()).decode()
        return (
            self.public_api_url
            + "/api/v1/documents/download?"
            + urlencode(
                {
                    "document": encoded,
                    "expires": expires,
                    "signature": self._signature(path, expires),
                }
            )
        )

    # Reject an expired or changed signed document link.
    def verify(self, document: str, expires: int, signature: str) -> tuple[Path, str]:
        try:
            path = base64.b64decode(
                document.encode(), altchars=b"-_", validate=True
            ).decode()
        except (ValueError, UnicodeError):
            raise HTTPException(403, "Invalid document link.")
        if expires < time.time() or not hmac.compare_digest(
            self._signature(path, expires), signature
        ):
            raise HTTPException(
                403, "Document link has expired or is invalid. Open the claim again."
            )
        target = self.file(path)
        if not target.is_file():
            raise HTTPException(404, "Document not found on this API server.")
        metadata = json.loads(self._metadata(path).read_text(encoding="utf-8"))
        return target, metadata["content_type"]


# Open the local document store using the configured storage folder.
def document_store():
    settings = get_settings()
    return LocalDocuments(settings.document_storage_path, settings.public_api_url)


# Check document access before sending the stored file to the caller.
@router.get("/download")
def download_document(document: str, expires: int, signature: str):
    store = document_store()
    target, content_type = store.verify(document, expires, signature)
    path = target.relative_to(store.root / "files").as_posix()
    return Response(
        store.download(path),
        media_type=content_type,
        headers={
            "Cache-Control": "private, no-store",
            "X-Content-Type-Options": "nosniff",
            "Content-Disposition": "attachment; filename*=UTF-8''" + quote(target.name),
        },
    )
