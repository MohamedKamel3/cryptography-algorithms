import 'package:crypto/algorithms/additive.dart';
import 'package:crypto/models/cipher_options.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cipher = AdditiveCipher();
  const options = CipherOptions.standard;

  test('round trip matches original text', () {
    const plain = 'HELLO WORLD';
    final encrypted = cipher.encrypt(plain, 5, options: options);
    final decrypted = cipher.decrypt(encrypted, 5, options: options);
    expect(decrypted, plain);
  });

  test('ignores non letters when configured', () {
    final customOptions = options.copyWith(ignoreNonLetters: true);
    final encrypted = cipher.encrypt('HELLO-123', 1, options: customOptions);
    expect(encrypted, 'IFMMP');
  });
}

