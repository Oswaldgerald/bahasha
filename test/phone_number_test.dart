import 'package:bahasha/core/formatting/phone_number.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sign-in phone numbers lose their separators', () {
    expect(normalizeSignInIdentifier(' 0712 345 678 '), '0712345678');
    expect(normalizeSignInIdentifier('+255 712-345-678'), '+255712345678');
  });

  test('usernames are only trimmed', () {
    expect(normalizeSignInIdentifier(' amina.mushi-1 '), 'amina.mushi-1');
  });

  test('every common Tanzanian mobile format gives one number', () {
    for (final input in [
      '712345678',
      '0712 345 678',
      '255712345678',
      '+255 712-345-678',
    ]) {
      expect(normalizeTanzanianMobile(input), '0712345678', reason: input);
    }
  });

  test('other numbers are not accepted', () {
    for (final input in ['', '0222123456', '071234567', '+254712345678']) {
      expect(normalizeTanzanianMobile(input), isNull, reason: input);
    }
  });
}
