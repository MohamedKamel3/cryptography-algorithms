import 'package:crypto/algorithms/vernam.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cipher = VernamCipher();

  test('round trip with equal length key', () {
    const text = 'SECRET';
    final encrypted = cipher.encrypt(text, 'XMCKLQ');
    final decrypted = cipher.decrypt(encrypted, 'XMCKLQ');
    expect(decrypted, text);
  });

  test('throws when key too short', () {
    expect(
      () => cipher.encrypt('LONGTEXT', 'SHORT'),
      throwsArgumentError,
    );
  });
}

