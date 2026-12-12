import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food/core/core.dart';
import 'package:food/features/addresses/data/address.dart';
import 'package:food/features/addresses/data/address_repository.dart';
import 'package:food/shared/shared.dart';

import '../../helpers/fake_server.dart';
import '../../helpers/fixtures.dart';

void main() {
  test('reads an address from Django and sends the same back', () {
    final json = addressJson(label: 'work');
    final address = Address.fromJson(json);
    expect(address.id, 1);
    expect(address.label, AddressLabel.work);
    // The id is part of the URL. Nothing is sent about the location, so that
    // Django keeps what it has.
    expect(
      address.toJson(),
      {...json}
        ..remove('id')
        ..remove('latitude')
        ..remove('longitude'),
    );
  });

  test('an unknown label becomes "other"', () {
    final address = Address.fromJson(addressJson(label: 'hotel'));
    expect(address.label, AddressLabel.other);
  });

  test('an answer without the expected fields is a normal error', () async {
    final server = FakeServer(
      (_) => FakeServer.json([
        {'id': 1},
      ]),
    );
    await expectLater(
      AddressRepository(server.dio).getAddresses(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          AppStrings.unexpectedResponse,
        ),
      ),
    );
  });

  test('formatPhone', () {
    expect(formatPhone('+919876543210'), '+91 98765 43210');
    expect(formatPhone('12345'), '12345'); // unknown format: unchanged
  });

  test('isValidPincode', () {
    expect(isValidPincode('231216'), isTrue);
    for (final wrong in ['', '23121', '2312167', '031216', '23121a']) {
      expect(isValidPincode(wrong), isFalse, reason: wrong);
    }
  });

  test('isValidPhone', () {
    expect(isValidPhone('9876543210'), isTrue);
    for (final wrong in ['', '987654321', '98765432101', '5876543210']) {
      expect(isValidPhone(wrong), isFalse, reason: wrong);
    }
  });

  testWidgets('the phone field drops +91 or 0 from a pasted number',
      (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AppTextField.phone(controller: controller)),
      ),
    );
    const expected = {
      '+91 98765 43210': '9876543210',
      '09876543210': '9876543210',
      '98765-43210': '9876543210',
      '9198765432': '9198765432', // a number that happens to start with 91
      '91987654321': '9198765432', // one digit too many: the last one goes
    };
    for (final MapEntry(key: pasted, value: result) in expected.entries) {
      await tester.enterText(find.byType(TextFormField), pasted);
      expect(controller.text, result, reason: pasted);
    }
  });
}
