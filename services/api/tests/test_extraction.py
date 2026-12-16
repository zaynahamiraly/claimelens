# File purpose: Checks document classification and extraction of names, dates, currencies, and amounts.

from app.extraction import (
    TextDocument,
    classify_document,
    detected_currency,
    extract_fields,
    normalize_money,
)
from app.routers.claims import valid_signature
import pytest


@pytest.mark.parametrize("text", [
    "Name: Central Hospital\nTotal: Rs 500.00",
    "Patient name:\nProvider: Central Hospital\nTotal: Rs 500.00",
    "Patient name: Dr Smith\nTotal: Rs 500.00",
    "Patient number: 12345\nName: Doctor Smith",
])
def test_provider_or_other_label_is_not_a_patient(text):
    fields, *_ = extract_fields(TextDocument("photo", text))
    assert not any(field.field_name == "patient_name" for field in fields)


def test_patient_name_stops_before_adjacent_field():
    fields, *_ = extract_fields(TextDocument("scan", "Patient name: Jane Doe Date: 01/12/2026"))
    assert next(f.normalized_value for f in fields if f.field_name == "patient_name") == "Jane Doe"


@pytest.mark.parametrize("label", [
    "Patient name", "Patien", "Help seeker", "Help seekeer", "Beneficiary",
    "Name", "Nom du patient", "Client name", "Patient full name", "Pt.",
])
def test_patient_aliases(label):
    fields, *_ = extract_fields(TextDocument("aliases", f"{label}: Jane Doe\nTotal: Rs 500.00"))
    patient = next(f for f in fields if f.field_name == "patient_name")
    assert patient.normalized_value == "Jane Doe"
    if label == "Name":
        assert patient.confidence <= 0.65


@pytest.mark.parametrize("label", [
    "Total", "Sum", "Sum total", "Amount", "Amt", "Amount due",
    "Net payable", "Montant total", "Somme totale", "Grand   total",
])
def test_total_aliases(label):
    _, amount, *_ = extract_fields(TextDocument("aliases", f"{label} = Rs 1250.00"))
    assert amount == "1250.00"


def test_grand_total_wins_over_ambiguous_amount_and_tax():
    _, amount, *_ = extract_fields(TextDocument("tax", "Amount: Rs 100.00\nVAT: Rs 15.00\nSum total: Rs 115.00"))
    assert amount == "115.00"


def test_doctor_name_is_not_used_as_generic_patient_name():
    fields, *_ = extract_fields(TextDocument("doctor", "Doctor name: John Smith\nName: John Smith\nTotal: Rs 500.00"))
    assert not any(f.field_name == "patient_name" for f in fields)


def test_tax_only_label_is_not_an_amount_alias():
    _, amount, *_ = extract_fields(TextDocument("tax", "Amount VAT: 15"))
    assert amount is None


def test_ocr_address_column_and_stamp_do_not_replace_doctor_heading():
    text = "Cnr. Example Street\nDr. A. Example\nDental Surgeon\nName:\nAdress\nMedecin Unclearstamp\nDate: 85/6"
    fields, amount, *_ = extract_fields(TextDocument("scan", text))
    values = {f.field_name: f.normalized_value for f in fields}
    assert values["provider_name"] == "Dr. A. Example"
    assert "patient_name" not in values
    assert "service_date" not in values
    assert amount is None


@pytest.mark.parametrize("date", ["31/02/26", "Z0/03./26", "85/6", "02.0426"])
def test_unreadable_or_invalid_dates_are_not_accepted(date):
    fields, *_ = extract_fields(TextDocument("scan", "Date: " + date))
    assert not any(f.field_name == "service_date" for f in fields)


@pytest.mark.parametrize("date", ["20/03/26", "20/03/2026", "02.04.26", "2026-03-20"])
def test_valid_local_dates_are_preserved(date):
    fields, *_ = extract_fields(TextDocument("scan", "Date: " + date))
    assert next(f.normalized_value for f in fields if f.field_name == "service_date") == date


def test_invoice_fields_are_extracted_from_document_content() -> None:
    text = """Vacoa Family Practice
FACTURE / INVOICE
Patient name: Loic Dookun
Date: 21/03/2025
TOTAL: Rs 620.00
"""
    fields, amount, currency, warnings = extract_fields(TextDocument("doc-1", text))

    values = {field.field_name: field.normalized_value for field in fields}
    assert values["patient_name"] == "Loic Dookun"
    assert amount == "620.00"
    assert currency == "MUR"
    assert warnings == 0


def test_receipt_ranking_uses_total_context_not_reference_number() -> None:
    text = """HOLISTIC MEDICAL CENTRE
RECEIPT No. 10137
Date: 10/04/2026
Balance: 300000
Shs. 650000
Total Shs. 650000
Kayunga District Uganda
"""
    _, amount, currency, _ = extract_fields(
        TextDocument("doc-2", text, method="ocr", source_confidence=0.8)
    )

    assert amount == "650000.00"
    assert currency == "UGX"


def test_classification_and_money_normalisation_are_not_filename_based() -> None:
    assert classify_document("Prescription\nRx amoxicillin")[0] == "PRESCRIPTION"
    assert normalize_money("MUR 3,040.50") == "3040.50"
    assert detected_currency("Total USD 50.00") == "USD"


def test_upload_signature_validation_rejects_spoofed_files() -> None:
    assert valid_signature(b"%PDF-1.7 example", "application/pdf")
    assert not valid_signature(b"not really a pdf", "application/pdf")
