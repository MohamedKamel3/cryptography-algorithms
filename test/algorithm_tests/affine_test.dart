import 'package:crypto/algorithms/affine.dart';
import 'package:crypto/models/cipher_options.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cipher = AffineCipher();
  const options = CipherOptions.standard;

  test('round trip recovers plaintext', () {
    const text = 'EDUCATION';
    final encrypted = cipher.encrypt(text, 5, 8, options: options);
    final decrypted = cipher.decrypt(encrypted, 5, 8, options: options);
    expect(decrypted, text);
  });

  test('invalid multiplier throws', () {
    expect(
      () => cipher.encrypt('HELLO', 13, 4, options: options),
      throwsArgumentError,
    );
  });
}

