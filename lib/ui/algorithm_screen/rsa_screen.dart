import '../../algorithms/rsa.dart';
import '../../models/algorithm_field.dart';
import '../../models/cipher_options.dart';
import '../../models/cipher_result.dart';
import '../../models/operation_record.dart';
import 'base_algorithm_screen.dart';

class RSAScreen extends AlgorithmScreenBase {
  const RSAScreen({super.key, required super.definition});

  @override
  AlgorithmScreenBaseState<RSAScreen> createState() => _RSAScreenState();
}

class _RSAScreenState extends AlgorithmScreenBaseState<RSAScreen> {
  final _cipher = const RSACipher();

  @override
  List<AlgorithmField> get fields => const [
        AlgorithmField(
          id: 'publicKey',
          labelEn: 'Public Key (n,e)',
          labelAr: 'المفتاح العام (n,e)',
          hintEn: 'e.g., 3233,17',
          hintAr: 'مثال: 3233,17',
        ),
        AlgorithmField(
          id: 'privateKey',
          labelEn: 'Private Key (n,d)',
          labelAr: 'المفتاح الخاص (n,d)',
          hintEn: 'e.g., 3233,2753',
          hintAr: 'مثال: 3233,2753',
        ),
      ];

  @override
  CipherResult runCipher(
    CipherAction action,
    String text,
    Map<String, String> fieldValues,
    CipherOptions options,
  ) {
    if (action == CipherAction.encrypt) {
      final publicKey = fieldValues['publicKey'] ?? '';
      if (publicKey.isEmpty) {
        throw ArgumentError('Public key is required for encryption');
      }
      return _cipher.encryptDetailed(text, publicKey, options: options);
    } else {
      final privateKey = fieldValues['privateKey'] ?? '';
      if (privateKey.isEmpty) {
        throw ArgumentError('Private key is required for decryption');
      }
      return _cipher.decryptDetailed(text, privateKey, options: options);
    }
  }
}

