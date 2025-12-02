import '../../algorithms/des.dart';
import '../../models/algorithm_field.dart';
import '../../models/cipher_options.dart';
import '../../models/cipher_result.dart';
import '../../models/operation_record.dart';
import 'base_algorithm_screen.dart';

class DESScreen extends AlgorithmScreenBase {
  const DESScreen({super.key, required super.definition});

  @override
  AlgorithmScreenBaseState<DESScreen> createState() => _DESScreenState();
}

class _DESScreenState extends AlgorithmScreenBaseState<DESScreen> {
  final _cipher = const DESCipher();

  @override
  List<AlgorithmField> get fields => const [
        AlgorithmField(
          id: 'key',
          labelEn: '64-bit Key (Hex)',
          labelAr: 'مفتاح 64 بت (سداسي عشري)',
          hintEn: 'e.g., 133457799BBCDFF1',
          hintAr: 'مثال: 133457799BBCDFF1',
        ),
      ];

  @override
  CipherResult runCipher(
    CipherAction action,
    String text,
    Map<String, String> fieldValues,
    CipherOptions options,
  ) {
    final key = fieldValues['key'] ?? '';
    // For DES key generation, we use the key field
    return _cipher.generateKeys(key, options);
  }
}

