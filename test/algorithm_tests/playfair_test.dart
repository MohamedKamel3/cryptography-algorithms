import 'package:crypto/algorithms/playfair.dart';
import 'package:crypto/models/cipher_options.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cipher = PlayfairCipher();
  const options = CipherOptions.standard;

  test('encrypts classic example', () {
    const message = 'HIDETHEGOLDINTHETREESTUMP';
    final result = cipher.encrypt(message, 'MONARCHY', options: options);
    expect(result, 'BMODZBXDNABEKUDMUIXMMOUVIF');
  });

  test('round trip respects filler rules', () {
    const text = 'BALLOON';
    final encrypted = cipher.encrypt(text, 'SECRET', options: options);
    final decrypted = cipher.decrypt(encrypted, 'SECRET', options: options);
    expect(decrypted.replaceAll('X', ''), contains('BALLOON'));
  });
}

