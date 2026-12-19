import 'package:flutter_test/flutter_test.dart';
import 'package:period_tracker/service/security_service.dart';

void main() {
  test('enables and verifies a PIN', () {
    final security = SecurityService();

    security.setPin('1234');

    expect(security.isLocked, isTrue);
    expect(security.verifyPin('1234'), isTrue);
    expect(security.verifyPin('0000'), isFalse);
  });
}
