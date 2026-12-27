final _separators = RegExp(r'[\s\-().]');
final _phoneLike = RegExp(r'^\+?\d{7,}$');
final _tanzanianMobile = RegExp(r'^(?:\+?255|0)?([67]\d{8})$');

/// Removes separators from an identifier typed as a phone number, and leaves
/// usernames as they were typed.
String normalizeSignInIdentifier(String value) {
  final compact = value.replaceAll(_separators, '');
  return _phoneLike.hasMatch(compact) ? compact : value.trim();
}

/// Returns the number as `07XXXXXXXX`, or null when it isn't a Tanzanian
/// mobile number. Accepts the `+255`, `255`, `0` and bare nine-digit forms.
String? normalizeTanzanianMobile(String value) {
  final compact = value.replaceAll(_separators, '');
  final subscriber = _tanzanianMobile.firstMatch(compact)?.group(1);
  return subscriber == null ? null : '0$subscriber';
}
