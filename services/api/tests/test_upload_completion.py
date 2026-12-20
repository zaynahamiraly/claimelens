# File purpose: Checks grouped upload saving, owner checks, and safe rollback on failure.

import asyncio
from types import SimpleNamespace
from unittest.mock import Mock

import pytest
from fastapi import HTTPException, UploadFile
from io import BytesIO

from app import firebase
from app.routers import claims


def gateway_for(monkeypatch, **overrides):
    monkeypatch.setattr(firebase.firestore, "transactional", lambda fn: fn)
    gateway = firebase.FirebaseGateway.__new__(firebase.FirebaseGateway)
    gateway.user = SimpleNamespace(id="owner", profile=SimpleNamespace(role="client"))
    claim = {"client_id": "owner", "status": "UPLOADED", "upload_complete": False, **overrides}
    reference = Mock()
    reference.get.return_value = SimpleNamespace(exists=True, to_dict=lambda: claim)
    reference.id = "claim"
    documents, events = Mock(), Mock()
    events.document.side_effect = [SimpleNamespace(id=f"event-{i}") for i in range(12)]
    transaction = Mock()
    gateway.db = Mock()
    gateway.db.transaction.return_value = transaction
    gateway.db.collection.side_effect = lambda name: {
        "claims": SimpleNamespace(document=lambda _: reference),
        "claim_documents": documents, "audit_events": events,
    }[name]
    return gateway, transaction, reference


def document(index=0):
    return {"claim_id": "claim", "uploaded_by": "owner",
            "storage_path": f"owner/claim/{index}.pdf", "original_name": f"{index}.pdf"}


def test_ten_documents_use_one_transaction_with_matching_audit_ids(monkeypatch):
    gateway, transaction, reference = gateway_for(monkeypatch)
    rows = asyncio.run(gateway.complete_upload("claim", [document(i) for i in range(10)]))
    gateway.db.transaction.assert_called_once()
    reference.get.assert_called_once_with(transaction=transaction)
    assert len(rows) == 10
    assert transaction.create.call_count == 21  # Ten documents, ten notices, one claim event.
    events = [c.args for c in transaction.create.call_args_list if c.args[1].get("event_type")]
    assert all(ref.id == value["id"] for ref, value in events)
    assert {e["metadata"]["document_id"] for _, e in events if e["event_type"] == "DOCUMENT_UPLOADED"} == {r["id"] for r in rows}
    assert all(r["extraction_status"] == "PENDING" and not r["include_in_total"] for r in rows)
    transaction.update.assert_called_once_with(reference, {"upload_complete": True})


@pytest.mark.parametrize("overrides,code", [({"client_id": "someone-else"}, 404),
    ({"upload_complete": True}, 409), ({"status": "PROCESSING"}, 409)])
def test_changed_claim_cannot_accept_upload_records(monkeypatch, overrides, code):
    gateway, transaction, _ = gateway_for(monkeypatch, **overrides)
    with pytest.raises(HTTPException) as error:
        asyncio.run(gateway.complete_upload("claim", [document()]))
    assert error.value.status_code == code
    transaction.create.assert_not_called()
    transaction.update.assert_not_called()


@pytest.mark.parametrize("changes", [{"uploaded_by": "other"}, {"claim_id": "other"},
    {"storage_path": "other/claim/file.pdf"}])
def test_document_ownership_is_checked_before_saving(monkeypatch, changes):
    gateway, transaction, _ = gateway_for(monkeypatch)
    with pytest.raises(HTTPException) as error:
        asyncio.run(gateway.complete_upload("claim", [{**document(), **changes}]))
    assert error.value.status_code == 403
    transaction.create.assert_not_called()


def test_route_removes_uploaded_files_if_grouped_save_fails(monkeypatch):
    from unittest.mock import AsyncMock
    gateway = SimpleNamespace(
        settings=SimpleNamespace(max_claim_documents=10, max_file_bytes=1024),
        records=AsyncMock(return_value=[{"id": "claim", "reference": "CLM-QA"}]),
        upload=AsyncMock(), delete_objects=AsyncMock(),
        complete_upload=AsyncMock(side_effect=RuntimeError("Database unavailable")),
    )
    monkeypatch.setattr(claims, "FirebaseGateway", lambda _: gateway)
    upload = UploadFile(filename="synthetic.pdf", file=BytesIO(b"%PDF-synthetic"),
                        headers={"content-type": "application/pdf"})
    with pytest.raises(RuntimeError, match="Database unavailable"):
        asyncio.run(claims.create_claim(SimpleNamespace(), [upload], "test-request-key-1234", SimpleNamespace(id="owner")))
    saved_path = gateway.upload.call_args.args[0]
    gateway.delete_objects.assert_awaited_once_with([saved_path])
    assert gateway.records.call_args.args[:2] == ("DELETE", "claims")


@pytest.mark.parametrize('details', ['not-json', '{"treatment_date":"not-a-date"}', '{"treatment_date":"2999-01-01"}', '{"description":"' + 'x'*2001 + '"}'])
def test_invalid_embedded_claim_details_create_no_records(monkeypatch, details):
    from unittest.mock import AsyncMock
    gateway = SimpleNamespace(settings=SimpleNamespace(max_claim_documents=10, max_file_bytes=1024), records=AsyncMock())
    monkeypatch.setattr(claims, 'FirebaseGateway', lambda _: gateway)
    upload = UploadFile(filename='synthetic.pdf', file=BytesIO(b'%PDF-synthetic'), headers={'content-type':'application/pdf'})
    with pytest.raises(HTTPException) as error:
        asyncio.run(claims.create_claim(SimpleNamespace(), [upload], 'test-request-key-1234', SimpleNamespace(id='owner'), information=details))
    assert error.value.status_code == 422
    gateway.records.assert_not_awaited()


def test_claim_details_are_saved_with_files_in_one_upload(monkeypatch):
    import json
    from unittest.mock import AsyncMock
    async def create(method, collection, **kwargs):
        assert (method, collection) == ('POST', 'claims')
        return [{**kwargs['json'], 'id':'claim', 'reference':'CLM-QA', 'warning_count':0, 'created_at':'2026-12-20T00:00:00Z'}]
    async def complete(claim_id, documents):
        return [{**d, 'id':f'doc-{i}', 'extraction_status':'PENDING', 'include_in_total':False} for i,d in enumerate(documents)]
    gateway = SimpleNamespace(settings=SimpleNamespace(max_claim_documents=10, max_file_bytes=1024),
        records=AsyncMock(side_effect=create), upload=AsyncMock(), complete_upload=AsyncMock(side_effect=complete))
    monkeypatch.setattr(claims, 'FirebaseGateway', lambda _: gateway)
    metadata = {'member_number':'MEMBER-42', 'policy_number':'POLICY-42', 'description':'Synthetic test', 'treatment_date':'2026-01-01'}
    upload=UploadFile(filename='synthetic.pdf', file=BytesIO(b'%PDF-synthetic'), headers={'content-type':'application/pdf'})
    result=asyncio.run(claims.create_claim(SimpleNamespace(), [upload], 'test-request-key-1234', SimpleNamespace(id='owner'), information=json.dumps(metadata)))
    assert result.information == metadata
    assert len(result.documents) == 1
    gateway.records.assert_awaited_once()
    gateway.complete_upload.assert_awaited_once()


def test_retry_reuses_saved_draft_and_updates_only_edited_information(monkeypatch):
    import json
    from unittest.mock import AsyncMock
    from app.routers import claim_tools
    gateway = SimpleNamespace(settings=SimpleNamespace(max_claim_documents=10, max_file_bytes=1024),
        records=AsyncMock(return_value=[{'id':'claim', 'reference':'CLM-QA', '_reused':True,
            'upload_complete':True, 'information':{}}]), upload=AsyncMock(), complete_upload=AsyncMock())
    monkeypatch.setattr(claims, 'FirebaseGateway', lambda _: gateway)
    saved = AsyncMock()
    result = object()
    monkeypatch.setattr(claim_tools, 'information', saved)
    monkeypatch.setattr(claims, 'get_claim', AsyncMock(return_value=result))
    upload=UploadFile(filename='synthetic.pdf', file=BytesIO(b'%PDF-synthetic'), headers={'content-type':'application/pdf'})
    actual=asyncio.run(claims.create_claim(SimpleNamespace(), [upload], 'same-request-key-1234', SimpleNamespace(id='owner'), information=json.dumps({'member_number':'EDITED-42'})))
    assert actual is result
    saved.assert_awaited_once()
    assert saved.call_args.args[1].member_number == 'EDITED-42'
    gateway.upload.assert_not_awaited()
    gateway.complete_upload.assert_not_awaited()
