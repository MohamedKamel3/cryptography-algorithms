import '../../algorithms/playfair.dart';
import '../../models/algorithm_field.dart';
import '../../models/cipher_options.dart';
import '../../models/cipher_result.dart';
import '../../models/operation_record.dart';
import 'base_algorithm_screen.dart';

class PlayfairScreen extends AlgorithmScreenBase {
  const PlayfairScreen({super.key, required super.definition});

  @override
  AlgorithmScreenBaseState<PlayfairScreen> createState() =>
      _PlayfairScreenState();
}

class _PlayfairScreenState
    extends AlgorithmScreenBaseState<PlayfairScreen> {
  final _cipher = const PlayfairCipher();

  @override
  List<AlgorithmField> get fields => const [
        AlgorithmField(
          id: 'key',
          labelEn: 'Keyword',
          labelAr: 'الكلمة المفتاحية',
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

