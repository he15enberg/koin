import 'package:flutter_test/flutter_test.dart';
import 'package:koin/utils/validators/validation.dart';

void main() {
  test('validateEmptyText', () {
    expect(Validators.validateEmptyText('Name', ''), 'Name is required.');
    expect(Validators.validateEmptyText('Name', '   '), 'Name is required.');
    expect(Validators.validateEmptyText('Name', 'Koin'), isNull);
  });

  test('validatePhoneNumber: exactly 10 digits', () {
    expect(Validators.validatePhoneNumber('9876543210'), isNull);
    expect(Validators.validatePhoneNumber('98765'), isNotNull);
    expect(Validators.validatePhoneNumber('98765432ab'), isNotNull);
    expect(Validators.validatePhoneNumber(''), 'Phone number is required.');
  });
}
