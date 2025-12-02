import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_settings.dart';
import '../providers/history_provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final languageCode = settings.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Text(languageCode == 'ar' ? 'الإعدادات' : 'Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection(context, languageCode == 'ar' ? 'اللغة' : 'Language', [
            DropdownButton<AppLanguage>(
              value: settings.language,
              onChanged: (value) {
                if (value != null) {
                  controller.setLanguage(value);
                }
              },
              items: AppLanguage.values
                  .map(
                    (lang) => DropdownMenuItem(
                      value: lang,
                      child: Text(
                        lang == AppLanguage.ar ? 'العربية' : 'English',
                      ),
                    ),
                  )
                  .toList(),
            ),
          ]),
          const SizedBox(height: 24),
          _buildSection(
            context,
            languageCode == 'ar' ? 'الوضع البصري' : 'Appearance',
            [
              DropdownButton<ThemeMode>(
                value: settings.themeMode,
                onChanged: (value) {
                  if (value != null) {
                    controller.setThemeMode(value);
                  }
                },
                items: ThemeMode.values
                    .map(
                      (mode) => DropdownMenuItem(
                        value: mode,
                        child: Text(_themeLabel(mode, languageCode)),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            context,
            languageCode == 'ar' ? 'المحفوظات والخصوصية' : 'History & privacy',
            [
              ListTile(
                leading: const Icon(Icons.delete_forever),
                title: Text(
                  languageCode == 'ar' ? 'مسح كامل السجل' : 'Clear all history',
                ),
                subtitle: Text(
                  languageCode == 'ar'
                      ? 'يحذف جميع العمليات المخزنة محلياً.'
                      : 'Removes all locally stored operations.',
                ),
                onTap: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final confirm =
                      await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(
                            languageCode == 'ar' ? 'تأكيد' : 'Confirm',
                          ),
                          content: Text(
                            languageCode == 'ar'
                                ? 'هل أنت متأكد من مسح السجل؟'
                                : 'Are you sure you want to clear all history?',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text(
                                languageCode == 'ar' ? 'إلغاء' : 'Cancel',
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: Text(
                                languageCode == 'ar' ? 'تأكيد' : 'Confirm',
                              ),
                            ),
                          ],
                        ),
                      ) ??
                      false;
                  if (confirm) {
                    await ref.read(historyServiceProvider).clearAll();
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          languageCode == 'ar'
                              ? 'تم المسح بنجاح'
                              : 'History cleared',
                        ),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  String _themeLabel(ThemeMode mode, String languageCode) {
    switch (mode) {
      case ThemeMode.system:
        return languageCode == 'ar' ? 'حسب النظام' : 'System';
      case ThemeMode.light:
        return languageCode == 'ar' ? 'فاتح' : 'Light';
      case ThemeMode.dark:
        return languageCode == 'ar' ? 'داكن' : 'Dark';
    }
  }
}
