import 'package:crypto/algorithms/rail_fence.dart';
import 'package:crypto/models/cipher_options.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cipher = RailFenceCipher();
  const options = CipherOptions.standard;

  test('encrypts known sample', () {
    final encrypted =
        cipher.encrypt('WEAREDISCOVEREDFLEEATONCE', 3, options: options);
    expect(encrypted, 'WECRLTEERDSOEEFEAOCAIVDEN');
  });

  test('decrypt recovers plaintext', () {
    const text = 'INFORMATIONSECURITY';
    final encrypted = cipher.encrypt(text, 4, options: options);
    final decrypted = cipher.decrypt(encrypted, 4, options: options);
    expect(decrypted, text);
  });
}

