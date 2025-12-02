import 'package:crypto/algorithms/autokey.dart';
import 'package:crypto/models/cipher_options.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cipher = AutokeyCipher();
  const options = CipherOptions.standard;

  test('round trip matches original', () {
    const text = 'KNOWLEDGEISPOWER';
    final encrypted = cipher.encrypt(text, 'QUEEN', options: options);
    final decrypted = cipher.decrypt(encrypted, 'QUEEN', options: options);
    expect(decrypted, text);
  });

  test('throws when key empty', () {
    expect(
      () => cipher.encrypt('HELLO', '', options: options),
      throwsArgumentError,
    );
  });
}

