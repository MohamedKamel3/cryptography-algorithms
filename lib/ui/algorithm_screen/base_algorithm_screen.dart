import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/algorithm_definition.dart';
import '../../models/algorithm_field.dart';
import '../../models/cipher_options.dart';
import '../../models/cipher_result.dart';
import '../../models/operation_record.dart';
import '../../providers/history_provider.dart';

abstract class AlgorithmScreenBase extends ConsumerStatefulWidget {
  const AlgorithmScreenBase({super.key, required this.definition});

  final AlgorithmDefinition definition;
}

abstract class AlgorithmScreenBaseState<T extends AlgorithmScreenBase>
    extends ConsumerState<T> {
  final _formKey = GlobalKey<FormState>();
  final _inputController = TextEditingController();
  late final Map<String, TextEditingController> _fieldControllers;
  late final TextEditingController _alphabetController;

  CipherResult? _result;
  String? _errorMessage;
  CipherOptions _options = CipherOptions.standard;
  String _alphabetInput = CipherOptions.defaultAlphabet;

  List<AlgorithmField> get fields;

  Map<String, String> get exampleFields => widget.definition.exampleParams;

  List<Widget> buildCustomNotices(String languageCode) => const [];

  @override
  void initState() {
    super.initState();
    _alphabetInput = _options.alphabet;
    _inputController.text = widget.definition.exampleInput;
    _alphabetController = TextEditingController(text: _alphabetInput);
    _fieldControllers = {
      for (final field in fields)
        field.id: TextEditingController(
          text: widget.definition.exampleParams[field.id] ?? '',
        ),
    };
  }

  @override
  void dispose() {
    _inputController.dispose();
    _alphabetController.dispose();
    for (final controller in _fieldControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  CipherResult runCipher(
    CipherAction action,
    String text,
    Map<String, String> fieldValues,
    CipherOptions options,
  );

  void _handleExample() {
    setState(() {
      _inputController.text = widget.definition.exampleInput;
      exampleFields.forEach((key, value) {
        _fieldControllers[key]?.text = value;
      });
      _errorMessage = null;
    });
  }

  Future<void> _handleRun(CipherAction action) async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final input = _inputController.text;
    if (input.isEmpty) {
      setState(() {
        _errorMessage = 'Please provide some text.';
      });
      return;
    }
    final fieldValues = {
      for (final entry in _fieldControllers.entries)
        entry.key: entry.value.text,
    };
    final cleanedAlphabet = _alphabetInput.isEmpty
        ? CipherOptions.defaultAlphabet
        : _alphabetInput;
    final options = _options.copyWith(alphabet: cleanedAlphabet.toUpperCase());
    try {
      final processedText = options.stripSpaces
          ? input.replaceAll(' ', '')
          : input;
      final result = runCipher(action, processedText, fieldValues, options);
      setState(() {
        _result = result;
        _errorMessage = null;
      });
      final parametersSummary = fieldValues.entries
          .map((entry) => '${entry.key}: ${entry.value}')
          .join(', ');
      await ref
          .read(historyControllerProvider(widget.definition.id).notifier)
          .addRecord(
            OperationRecord(
              algorithmId: widget.definition.id,
              action: action,
              input: input,
              parametersSummary: parametersSummary,
              output: result.output,
            ),
          );
    } on ArgumentError catch (error) {
      setState(() {
        _errorMessage = error.message?.toString() ?? error.toString();
      });
    } catch (error) {
      setState(() {
        _errorMessage = error.toString();
      });
    }
  }

  Widget buildField(AlgorithmField field, String languageCode) {
    final controller = _fieldControllers[field.id]!;
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: field.label(languageCode),
        hintText: field.hint(languageCode),
      ),
      keyboardType: field.keyboardType,
      validator: (value) {
        final raw = value ?? '';
        if (raw.isEmpty) {
          return languageCode == 'ar'
              ? 'هذا الحقل مطلوب'
              : 'This field is required';
        }
        if (field.validator != null) {
          return field.validator!(raw);
        }
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(historyControllerProvider(widget.definition.id));
    final languageCode = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.definition.name(languageCode)),
        actions: [
          IconButton(
            tooltip: 'Load Example',
            onPressed: _handleExample,
            icon: const Icon(Icons.lightbulb),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(widget.definition.description(languageCode)),
            const SizedBox(height: 12),
            ...buildCustomNotices(languageCode),
            const SizedBox(height: 16),
            _buildInputCard(languageCode),
            const SizedBox(height: 16),
            _buildOptionsCard(languageCode),
            const SizedBox(height: 16),
            _buildActionsRow(languageCode),
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (_result != null) ...[
              const SizedBox(height: 16),
              _buildResultCard(context, languageCode),
              if (_result!.steps.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildSteps(languageCode),
              ],
            ],
            const SizedBox(height: 16),
            _buildHistorySection(history, languageCode),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard(String languageCode) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              languageCode == 'ar' ? 'النص' : 'Text',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _inputController,
              maxLines: null,
              decoration: InputDecoration(
                hintText: languageCode == 'ar'
                    ? 'أدخل النص هنا'
                    : 'Enter text here',
              ),
            ),
            const SizedBox(height: 16),
            ...fields.map(
              (field) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: buildField(field, languageCode),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionsCard(String languageCode) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            SwitchListTile(
              value: _options.ignoreNonLetters,
              onChanged: (value) {
                setState(() {
                  _options = _options.copyWith(ignoreNonLetters: value);
                });
              },
              title: Text(
                languageCode == 'ar'
                    ? 'تجاهل الرموز غير الأبجدية'
                    : 'Ignore non-letters',
              ),
            ),
            SwitchListTile(
              value: _options.preserveCase,
              onChanged: (value) {
                setState(() {
                  _options = _options.copyWith(preserveCase: value);
                });
              },
              title: Text(
                languageCode == 'ar' ? 'الحفاظ على حالة الحروف' : 'Keep case',
              ),
            ),
            SwitchListTile(
              value: _options.stripSpaces,
              onChanged: (value) {
                setState(() {
                  _options = _options.copyWith(stripSpaces: value);
                });
              },
              title: Text(
                languageCode == 'ar'
                    ? 'إزالة المسافات قبل التشغيل'
                    : 'Strip spaces before running',
              ),
            ),
            TextFormField(
              controller: _alphabetController,
              decoration: InputDecoration(
                labelText: languageCode == 'ar'
                    ? 'أبجدية مخصصة'
                    : 'Custom alphabet',
              ),
              onChanged: (value) {
                setState(() {
                  _alphabetInput = value;
                });
              },
              validator: (value) {
                if ((value ?? '').isEmpty) {
                  return languageCode == 'ar'
                      ? 'أدخل أبجدية صحيحة'
                      : 'Alphabet cannot be empty';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsRow(String languageCode) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () => _handleRun(CipherAction.encrypt),
            child: Text(languageCode == 'ar' ? 'تشفير' : 'Encrypt'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton(
            onPressed: () => _handleRun(CipherAction.decrypt),
            child: Text(languageCode == 'ar' ? 'فك التشفير' : 'Decrypt'),
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard(BuildContext context, String languageCode) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  languageCode == 'ar' ? 'النتيجة' : 'Result',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  tooltip: languageCode == 'ar' ? 'نسخ' : 'Copy',
                  onPressed: () {
                    final text = _result?.output ?? '';
                    Clipboard.setData(ClipboardData(text: text));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          languageCode == 'ar'
                              ? 'تم النسخ'
                              : 'Copied to clipboard',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.copy),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SelectableText(_result?.output ?? ''),
          ],
        ),
      ),
    );
  }

  Widget _buildSteps(String languageCode) {
    return ExpansionTile(
      title: Text(
        languageCode == 'ar' ? 'الخطوات التفصيلية' : 'Step-by-step breakdown',
      ),
      children: [
        for (final step in _result!.steps)
          ListTile(
            dense: true,
            leading: const Icon(Icons.bolt, size: 16),
            title: Text(step),
          ),
      ],
    );
  }

  Widget _buildHistorySection(
    List<OperationRecord> history,
    String languageCode,
  ) {
    final controller = ref.read(
      historyControllerProvider(widget.definition.id).notifier,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  languageCode == 'ar' ? 'السجل المحلي' : 'Local history',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => controller.clear(),
                  child: Text(languageCode == 'ar' ? 'مسح' : 'Clear history'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (history.isEmpty)
              Text(
                languageCode == 'ar'
                    ? 'لا توجد عمليات بعد.'
                    : 'No operations yet.',
              )
            else
              ...history.map(
                (record) => ListTile(
                  dense: true,
                  title: Text(
                    '${record.action.name.toUpperCase()} → ${record.output}',
                  ),
                  subtitle: Text(
                    '${languageCode == 'ar' ? 'النص قبل التنفيذ' : 'Input'}: ${record.input}\n'
                    '${languageCode == 'ar' ? 'المعاملات' : 'Parameters'}: ${record.parametersSummary}\n'
                    '${languageCode == 'ar' ? 'الوقت' : 'Time'}: ${record.timestamp}',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
