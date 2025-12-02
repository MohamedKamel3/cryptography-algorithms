import 'package:crypto/algorithms/dna.dart';
import 'package:crypto/models/cipher_options.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final cipher = DnaCipher();
  const options = CipherOptions.standard;

  test('round trip with default mapping', () {
    const text = 'HELLO';
    final encrypted = cipher.encrypt(text, options: options);
    final decrypted = cipher.decrypt(encrypted, options: options);
    expect(decrypted, text);
  });

  test('custom mapping must be unique and two-bit', () {
    expect(
      () => cipher.encrypt(
        'HELLO',
        customMapping: {'A': '00', 'C': '00', 'G': '10', 'T': '11'},
      ),
      throwsArgumentError,
    );
  });
}

