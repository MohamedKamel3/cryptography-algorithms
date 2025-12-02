import 'package:flutter/material.dart';

import '../../algorithms/vernam.dart';
import '../../models/algorithm_field.dart';
import '../../models/cipher_options.dart';
import '../../models/cipher_result.dart';
import '../../models/operation_record.dart';
import 'base_algorithm_screen.dart';

class VernamScreen extends AlgorithmScreenBase {
  const VernamScreen({super.key, required super.definition});

  @override
  AlgorithmScreenBaseState<VernamScreen> createState() =>
      _VernamScreenState();
}

class _VernamScreenState
    extends AlgorithmScreenBaseState<VernamScreen> {
  final _cipher = const VernamCipher();

  @override
  List<AlgorithmField> get fields => const [
        AlgorithmField(
          id: 'key',
          labelEn: 'One-time pad key',
          labelAr: 'مفتاح لمرة واحدة',
        ),
      ];

  @override
  List<Widget> buildCustomNotices(String languageCode) {
    return [
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.red.withValues(alpha: 0.1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              languageCode == 'ar'
                  ? 'يجب أن يكون طول المفتاح مساوياً للرسالة ولا يعاد استخدامه.'
                  : 'Key length must match the message and must never be reused.',
            ),
            const SizedBox(height: 8),
            Text(
              languageCode == 'ar'
                  ? 'الناتج يعرض كسلسلة ست عشرية، واستخدم نفس الصيغة عند فك التشفير.'
                  : 'Output is uppercase hexadecimal; paste hex input when decrypting.',
            ),
          ],
        ),
      ),
    ];
  }

  @override
  CipherResult runCipher(
    CipherAction action,
    String text,
    Map<String, String> fieldValues,
    CipherOptions options,
  ) {
    final key = fieldValues['key']!;
    return action == CipherAction.encrypt
        ? _cipher.encryptDetailed(text, key)
        : _cipher.decryptDetailed(text, key);
  }
}

