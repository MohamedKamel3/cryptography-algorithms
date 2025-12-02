import '../../algorithms/aes.dart';
import '../../models/algorithm_field.dart';
import '../../models/cipher_options.dart';
import '../../models/cipher_result.dart';
import '../../models/operation_record.dart';
import 'base_algorithm_screen.dart';

class AESScreen extends AlgorithmScreenBase {
  const AESScreen({super.key, required super.definition});

  @override
  AlgorithmScreenBaseState<AESScreen> createState() => _AESScreenState();
}

class _AESScreenState extends AlgorithmScreenBaseState<AESScreen> {
  final _cipher = const AESCipher();

  @override
  List<AlgorithmField> get fields => const [
        AlgorithmField(
          id: 'state',
          labelEn: 'State Matrix (32 hex chars)',
          labelAr: 'مصفوفة الحالة (32 حرف سداسي عشري)',
          hintEn: 'e.g., 193DE3BEA0F4E22B9AC68D2AE9F84808',
          hintAr: 'مثال: 193DE3BEA0F4E22B9AC68D2AE9F84808',
        ),
      ];

  @override
  CipherResult runCipher(
    CipherAction action,
    String text,
    Map<String, String> fieldValues,
    CipherOptions options,
  ) {
    final state = fieldValues['state'] ?? '';
    return action == CipherAction.encrypt
        ? _cipher.shiftRows(state, options)
        : _cipher.shiftRowsInv(state, options);
  }
}

