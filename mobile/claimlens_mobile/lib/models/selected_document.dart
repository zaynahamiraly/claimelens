// File purpose: Holds a selected file's name, type, bytes, and size before upload.

import 'dart:typed_data';

// Defines the selected document used in this part of the app.
class SelectedDocument {
  const SelectedDocument({
    required this.name,
    required this.mimeType,
    required this.bytes,
  });
  final String name;
  final String mimeType;
  final Uint8List bytes;
}
