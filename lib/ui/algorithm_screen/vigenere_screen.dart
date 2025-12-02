import '../../algorithms/vigenere.dart';
import '../../models/algorithm_field.dart';
import '../../models/cipher_options.dart';
import '../../models/cipher_result.dart';
import '../../models/operation_record.dart';
import 'base_algorithm_screen.dart';

class VigenereScreen extends AlgorithmScreenBase {
  const VigenereScreen({super.key, required super.definition});

  @override
  AlgorithmScreenBaseState<VigenereScreen> createState() =>
      _VigenereScreenState();
}

class _VigenereScreenState
    extends AlgorithmScreenBaseState<VigenereScreen> {
  final _cipher = const VigenereCipher();

  @override
  List<AlgorithmField> get fields => const [
        AlgorithmField(
          id: 'key',
          labelEn: 'Key',
          labelAr: 'المفتاح',
        ),
      ];

  @override
  CipherResult runCipher(
    CipherAction action,
    String text,
    Map<String, String> fieldValues,
    CipherOptions options,
  ) {
    final key = fieldValues['key']!;
    return action == CipherAction.encrypt
        ? _cipher.encryptDetailed(text, key, options: options)
        : _cipher.decryptDetailed(text, key, options: options);
  }
}

