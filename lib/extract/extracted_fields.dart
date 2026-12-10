// As Above, So Below. As Within, So Without.
// The Future Dictates the Past and the Past is Always Present.

class ExtractedFieldValue {
  final String? value;
  final bool needsCheck;

  const ExtractedFieldValue({
    required this.value,
    this.needsCheck = false,
  });
}

class ExtractedFields {
  final ExtractedFieldValue total;
  final ExtractedFieldValue dateIso;
  final ExtractedFieldValue vendorOrTitle;

  const ExtractedFields({
    required this.total,
    required this.dateIso,
    required this.vendorOrTitle,
  });
}
