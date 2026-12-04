import 'package:flutter_test/flutter_test.dart';
import 'package:megrim/l10n/formats.dart';
import 'package:megrim/models/decimal_input.dart';

void main() {
  test('an edit field shows a stored decimal the way the locale types it', () {
    expect(Formats('en_US').decimalInput(5.2), '5.2');
    expect(Formats('cs_CZ').decimalInput(5.2), '5,2');
    expect(Formats('pl_PL').decimalInput(7.25), '7,25');
    // Whatever the field shows reads back as the same number.
    for (final locale in ['en_US', 'cs_CZ', 'pl_PL']) {
      expect(parseDecimalInput(Formats(locale).decimalInput(6.5)), 6.5);
    }
  });
}
