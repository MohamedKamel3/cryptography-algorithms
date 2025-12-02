import '../../algorithms/autokey.dart';
import '../../models/algorithm_field.dart';
import '../../models/cipher_options.dart';
import '../../models/cipher_result.dart';
import '../../models/operation_record.dart';
import 'base_algorithm_screen.dart';

class AutokeyScreen extends AlgorithmScreenBase {
  const AutokeyScreen({super.key, required super.definition});

  @override
  AlgorithmScreenBaseState<AutokeyScreen> createState() =>
      _AutokeyScreenState();
}

class _AutokeyScreenState
    extends AlgorithmScreenBaseState<AutokeyScreen> {
  final _cipher = const AutokeyCipher();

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

