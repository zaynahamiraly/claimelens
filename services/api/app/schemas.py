# File purpose: Defines the fields and validation rules accepted or returned by the API.

from __future__ import annotations

from datetime import datetime
from decimal import Decimal
from typing import Any, Literal
from uuid import UUID

from pydantic import BaseModel, Field, field_validator


Role = Literal["client", "claims_officer", "supervisor", "administrator", "finance"]


# Profile fields returned for a signed-in client or staff member.
class Profile(BaseModel):
    id: str
    display_name: str
    role: Role
    status: str
    email: str | None = None
    phone: str = ""
    theme: Literal["system", "light", "dark"] = "system"
    notifications_enabled: bool = True
    permissions: list[str] = Field(default_factory=list)
    email_verified: bool = False
    must_change_password: bool = False
    verification_required: bool = False


# The email and password accepted by sign-in.
class LoginRequest(BaseModel):
    email: str = Field(min_length=3)
    password: str = Field(min_length=1)


# The refresh token used to request a new session.
class RefreshRequest(BaseModel):
    refresh_token: str = Field(min_length=1)


# The tokens, expiry, and user profile returned after successful authentication.
class AuthSession(BaseModel):
    access_token: str
    refresh_token: str
    expires_in: int
    token_type: str = "bearer"
    user: Profile


# One proposed OCR field with its value, reading score, and source.
class ExtractedField(BaseModel):
    id: str | None = None
    document_id: str | None = None
    field_name: str
    raw_value: str
    normalized_value: str
    confidence: float
    extraction_method: str
    page_number: int = 1


# One uploaded document and its extraction and amount review information.
class ClaimDocument(BaseModel):
    id: str
    original_name: str
    document_type: str
    mime_type: str
    size_bytes: int
    extraction_status: str
    extracted_amount: Decimal | None = None
    extracted_currency: str | None = None
    confirmed_amount: Decimal | None = None
    confirmed_currency: str | None = None
    client_proposed_amount: Decimal | None = None
    client_proposed_currency: str | None = None
    client_reported_incorrect_amount: bool = False
    amount_confidence: float | None = None
    include_in_total: bool = False
    duplicate_of: str | None = None
    extraction_notes: str | None = None
    signed_url: str | None = None
    fields: list[ExtractedField] = Field(default_factory=list)


# The short claim information used in lists and cards.
class ClaimSummary(BaseModel):
    id: str
    reference: str
    patient_name: str
    provider_name: str
    claimed_amount: Decimal | None = None
    currency: str
    status: str
    warning_count: int = 0
    created_at: datetime
    assigned_to: str | None = None


# A full claim response including documents, fields, and workflow information.
class ClaimDetails(ClaimSummary):
    information: dict[str, Any] = Field(default_factory=dict)
    documents: list[ClaimDocument] = Field(default_factory=list)
    audit_events: list[dict[str, Any]] = Field(default_factory=list)
    available_actions: list[str] = Field(default_factory=list)
    information_requests: list[dict[str, Any]] = Field(default_factory=list)
    workflow: dict[str, Any] = Field(default_factory=dict)


# The client's choice to include a document and its checked amount and currency.
class DocumentConfirmation(BaseModel):
    id: str
    include: bool
    amount: Decimal | None = None
    currency: str | None = None


# The identity of an OCR field and the replacement value entered by a reviewer.
class FieldCorrection(BaseModel):
    id: UUID
    value: str = Field(min_length=1, max_length=500)


# Names, document choices, and corrected fields submitted for confirmation.
class ConfirmClaimRequest(BaseModel):
    patient_name: str = Field(min_length=2, max_length=200)
    provider_name: str = Field(min_length=2, max_length=200)
    documents: list[DocumentConfirmation]
    fields: list[FieldCorrection] = Field(default_factory=list)


# The claim status and result returned after document processing.
class ProcessResult(BaseModel):
    claim_reference: str
    status: str
    document_count: int
    extracted_field_count: int


# Claim counts and recent claims returned for the dashboard.
class DashboardSummary(BaseModel):
    action_required_claims: list[ClaimSummary] = Field(default_factory=list)
    unassigned: int = 0
    by_status: dict[str, int] = Field(default_factory=dict)
    total_claims: int
    processing: int
    review_required: int
    verified: int
    processing_failed: int
    recent_claims: list[ClaimSummary]


# An email address accepted for an account email request.
class EmailRequest(BaseModel):
    email: str = Field(
        min_length=3, max_length=254, pattern=r"^[^\s@]+@[^\s@]+\.[^\s@]+$"
    )


# The name, email, and password accepted for a new client account.
class SignupRequest(EmailRequest):
    display_name: str = Field(min_length=2, max_length=120)
    password: str = Field(min_length=12, max_length=128)

    # Reject a blank or too-short name before saving the request.
    @field_validator("display_name")
    @classmethod
    def valid_name(cls, value):
        if len(value.strip()) < 2:
            raise ValueError("Enter a name with at least two characters.")
        return value.strip()
