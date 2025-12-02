import 'package:crypto/algorithms/multiplicative.dart';
import 'package:crypto/models/cipher_options.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cipher = MultiplicativeCipher();
  const options = CipherOptions.standard;

  test('round trip maintains plaintext', () {
    const message = 'CRYPTOGRAPHY';
    final encrypted = cipher.encrypt(message, 5, options: options);
    final decrypted = cipher.decrypt(encrypted, 5, options: options);
    expect(decrypted, message);
  });

  test('throws when multiplier not coprime', () {
    expect(
      () => cipher.encrypt('HELLO', 13, options: options),
      throwsArgumentError,
    );
  });
}

