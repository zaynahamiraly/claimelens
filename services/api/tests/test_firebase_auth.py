# File purpose: Checks Firebase sign-in errors, refresh responses, and account status handling.

from types import SimpleNamespace
from unittest.mock import AsyncMock
from unittest.mock import Mock
import asyncio
import pytest
from fastapi import HTTPException
from fastapi.testclient import TestClient
from app.main import app
from app.routers import auth
from app.firebase import can_access_claim


@pytest.mark.parametrize(
    "role", ["administrator", "claims_officer", "supervisor", "client"]
)
def test_existing_profile_role_and_status_survive_login_profile_check(
    monkeypatch, role
):
    from app.firebase import FirebaseGateway
    from app import firebase

    existing = {
        "id": "existing",
        "role": role,
        "status": "inactive",
        "display_name": "Existing User",
    }
    snapshot = SimpleNamespace(exists=True, to_dict=lambda: dict(existing))
    reference = SimpleNamespace(get=lambda **kwargs: snapshot)
    transaction = Mock()
    store = FirebaseGateway.__new__(FirebaseGateway)
    store.db = SimpleNamespace(
        collection=lambda name: SimpleNamespace(document=lambda uid: reference),
        transaction=lambda: transaction,
    )
    monkeypatch.setattr(firebase.firestore, "transactional", lambda function: function)
    actual = asyncio.run(
        store.ensure_profile("existing", "New name", "existing@example.com")
    )
    assert actual == existing
    transaction.set.assert_not_called()
    transaction.update.assert_not_called()


def test_duplicate_signup_never_changes_staff_profile(monkeypatch):
    upstream = AsyncMock(
        side_effect=HTTPException(
            400, "An account already exists. Sign in or reset your password."
        )
    )
    gateway = Mock()
    monkeypatch.setattr(auth, "firebase_request", upstream)
    monkeypatch.setattr(auth, "FirebaseGateway", gateway)
    with TestClient(app) as client:
        response = client.post(
            "/api/v1/auth/signup",
            json={
                "email": "admin@claimlens.com",
                "display_name": "Someone",
                "password": "long-password",
            },
        )
    assert response.status_code == 400
    gateway.assert_not_called()


def test_claim_access_is_scoped_by_role():
    claim = {"client_id": "owner", "assigned_to": "officer"}
    for uid, role, expected in [
        ("owner", "client", True),
        ("other", "client", False),
        ("officer", "claims_officer", True),
        ("other", "claims_officer", False),
        ("boss", "supervisor", True),
        ("admin", "administrator", True),
    ]:
        user = SimpleNamespace(id=uid, profile=SimpleNamespace(role=role))
        assert can_access_claim(user, claim) == expected


def test_signup_does_not_accept_client_supplied_role(monkeypatch):
    upstream = AsyncMock(
        return_value={"localId": "new-client", "idToken": "test-token"}
    )
    profile = AsyncMock()
    monkeypatch.setattr(auth, "firebase_request", upstream)
    monkeypatch.setattr(
        auth, "FirebaseGateway", lambda request: SimpleNamespace(ensure_profile=profile)
    )
    with TestClient(app) as client:
        result = client.post(
            "/api/v1/auth/signup",
            json={
                "email": "Client@example.com",
                "display_name": "Client",
                "password": "long-password",
                "role": "administrator",
            },
        )
    assert result.status_code == 200
    assert profile.call_args.args == ("new-client", "Client", "client@example.com")
    assert upstream.call_args_list[0].args[2]["email"] == "client@example.com"
    assert "role" not in upstream.call_args_list[0].args[2]
    assert "idToken" not in result.json()


def test_recovery_uses_firebase_hosted_link(monkeypatch):
    upstream = AsyncMock(return_value={})
    monkeypatch.setattr(auth, "firebase_request", upstream)
    with TestClient(app) as client:
        result = client.post(
            "/api/v1/auth/forgot-password", json={"email": "client@example.com"}
        )
    assert result.status_code == 200
    assert upstream.call_args.args[2]["requestType"] == "PASSWORD_RESET"
    assert "link" in result.json()["message"]


def test_password_validation_precedes_network(monkeypatch):
    upstream = AsyncMock()
    monkeypatch.setattr(auth, "firebase_request", upstream)
    with TestClient(app) as client:
        result = client.post(
            "/api/v1/auth/signup",
            json={
                "email": "client@example.com",
                "display_name": "Client",
                "password": "short",
            },
        )
    assert result.status_code == 422
    upstream.assert_not_called()


def test_invalid_firebase_token_is_rejected(monkeypatch):
    from app import security

    monkeypatch.setattr(security, "firebase_app", lambda: None)
    monkeypatch.setattr(
        security.auth,
        "verify_id_token",
        lambda *a, **kw: (_ for _ in ()).throw(ValueError("bad token")),
    )
    with TestClient(app) as client:
        response = client.get(
            "/api/v1/profile", headers={"Authorization": "Bearer invalid"}
        )
    assert response.status_code == 401


# Placeholder demo accounts should not trigger confirmation emails or gain staff rights.
def test_demo_signup_skips_verification_email(monkeypatch):
    upstream = AsyncMock(return_value={"localId": "demo-client", "idToken": "test-token"})
    profile = AsyncMock()
    monkeypatch.setattr(auth, "firebase_request", upstream)
    monkeypatch.setattr(auth, "get_settings", lambda: SimpleNamespace(require_email_verification=False))
    monkeypatch.setattr(auth, "FirebaseGateway", lambda _: SimpleNamespace(ensure_profile=profile))
    with TestClient(app) as client:
        response = client.post('/api/v1/auth/signup', json={
            'email': 'demo@example.com', 'display_name': 'Demo Client',
            'password': 'Synthetic-demo-password!', 'role': 'administrator',
        })
    assert response.status_code == 200
    assert response.json()['message'] == 'Account created. You can now sign in.'
    assert profile.call_args.kwargs['verification_required'] is False
    upstream.assert_awaited_once()
    assert 'role' not in upstream.call_args.args[2]


@pytest.mark.parametrize('required', [True, False])
def test_profile_reports_effective_policy_without_claiming_email_is_verified(monkeypatch, required):
    from app import security
    record = {'id': 'demo', 'role': 'client', 'status': 'active',
              'display_name': 'Demo Client', 'email': 'demo@example.com',
              'verification_required': True}
    monkeypatch.setattr(security, 'firebase_app', lambda: None)
    monkeypatch.setattr(security.auth, 'verify_id_token', lambda *a, **kw: {
        'uid': 'demo', 'email': 'demo@example.com', 'email_verified': False,
    })
    monkeypatch.setattr(security, 'FirebaseGateway', lambda _: SimpleNamespace(profile=AsyncMock(return_value=record)))
    monkeypatch.setattr(security, 'get_settings', lambda: SimpleNamespace(require_email_verification=required))
    with TestClient(app) as client:
        response = client.get('/api/v1/profile', headers={'Authorization': 'Bearer test-token'})
    assert response.status_code == 200
    assert response.json()['verification_required'] is required
    assert response.json()['email_verified'] is False


@pytest.mark.parametrize('required', [True, False])
def test_login_session_uses_effective_policy_for_existing_accounts(monkeypatch, required):
    record = {'id': 'demo', 'role': 'client', 'status': 'active',
              'display_name': 'Demo Client', 'verification_required': True}
    monkeypatch.setattr(auth, 'firebase_app', lambda: None)
    monkeypatch.setattr(auth.auth, 'get_user', lambda *a, **kw: SimpleNamespace(
        disabled=False, display_name='Demo Client', email='demo@example.com', email_verified=False))
    monkeypatch.setattr(auth, 'FirebaseGateway', lambda _: SimpleNamespace(ensure_profile=AsyncMock(return_value=record)))
    monkeypatch.setattr(auth, 'get_settings', lambda: SimpleNamespace(require_email_verification=required))
    result = asyncio.run(auth.session(SimpleNamespace(), {
        'localId': 'demo', 'idToken': 'test-token', 'refreshToken': 'test-refresh',
    }))
    assert result.user.verification_required is required
    assert result.user.email_verified is False


@pytest.mark.parametrize('required,expected_status', [(True, 403), (False, 418)])
def test_confirmation_policy_is_configurable_before_other_claim_checks(monkeypatch, required, expected_status):
    from app import firebase
    from app.routers import claim_tools
    store = firebase.FirebaseGateway.__new__(firebase.FirebaseGateway)
    store.user = SimpleNamespace(profile=SimpleNamespace(verification_required=True, email_verified=False))
    monkeypatch.setattr(firebase, 'get_settings', lambda: SimpleNamespace(require_email_verification=required))
    policy = AsyncMock(side_effect=HTTPException(418, 'Reached normal claim checks'))
    monkeypatch.setattr(claim_tools, 'business_settings', policy)
    with pytest.raises(HTTPException) as error:
        asyncio.run(store.confirm('claim', SimpleNamespace()))
    assert error.value.status_code == expected_status
    assert policy.await_count == (0 if required else 1)
