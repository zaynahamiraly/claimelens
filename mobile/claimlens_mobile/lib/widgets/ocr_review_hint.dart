// File purpose: Turns an OCR score into a review hint without claiming measured accuracy.

// Extraction scores are not calibrated probabilities of a correct field.
// Show a cautious reading hint instead of treating the score as measured accuracy.
String ocrReviewHint(double? score,
    {bool humanCorrected = false, bool hasReading = false}) {
  if (humanCorrected) return 'Previously corrected - compare with the source';
  if (score == null) {
    return hasReading
        ? 'Check this value against the source document'
        : 'Not found by OCR - check the source and enter manually';
  }
  if (!score.isFinite || score < 0.8) {
    return 'Uncertain reading - compare with the source and correct it';
  }
  return 'OCR suggestion - check the spelling and value in the source';
}
