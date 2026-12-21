import 'package:flutter_test/flutter_test.dart';

import 'package:period_tracker/service/security_service.dart';

void main() {
  group('SecurityService', () {
    late SecurityService service;

    setUp(() {
      service = SecurityService();
    });

    // 3 correct test cases

    // correct test case 1
    test('starts with the app lock disabled', () {
      expect(service.isLocked, isFalse);
    });

    // correct test case 2
    test('enables the lock after setting a PIN', () {
      service.setPin('2468');

      expect(service.isLocked, isTrue);
      expect(service.verifyPin('2468'), isTrue);
    });

    // correct test case 3
    test('disables the lock when requested', () {
      service.setPin('2468');
      service.disableLock();

      expect(service.isLocked, isFalse);
      expect(service.verifyPin('2468'), isFalse);
    });

    // incorrect-input test case 1
    test('rejects a wrong PIN', () {
      service.setPin('2468');

      expect(service.verifyPin('1357'), isFalse);
    });

    // incorrect-input test case 2
    test('rejects an incorrect security answer', () {
      service.setSecurityQuestion('Favourite colour?', 'Blue');

      expect(service.verifySecurityAnswer('Green'), isFalse);
    });
  });
}

