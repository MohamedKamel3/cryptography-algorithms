import 'package:crypto/algorithms/vigenere.dart';
import 'package:crypto/models/cipher_options.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cipher = VigenereCipher();
  const options = CipherOptions.standard;

  test('classic example encrypts correctly', () {
    final encrypted = cipher.encrypt('ATTACKATDAWN', 'LEMON', options: options);
    expect(encrypted, 'LXFOPVEFRNHR');
  });

  test('round trip recovers original text', () {
    const text = 'CRYPTOGRAPHY';
    final encrypted = cipher.encrypt(text, 'SECRET', options: options);
    final decrypted = cipher.decrypt(encrypted, 'SECRET', options: options);
    expect(decrypted, text);
  });
}

