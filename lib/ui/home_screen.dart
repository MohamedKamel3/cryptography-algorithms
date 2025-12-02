import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/algorithm_category.dart';
import '../models/algorithm_definition.dart';
import '../providers/algorithm_registry.dart';
import '../providers/settings_provider.dart';
import 'algorithm_screen/screen_factory.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final algorithms = ref.watch(algorithmRegistryProvider);
    final settings = ref.watch(settingsControllerProvider);
    final languageCode = settings.languageCode;
    final filtered = algorithms.where((algo) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return algo.nameEn.toLowerCase().contains(q) ||
          algo.nameAr.toLowerCase().contains(q) ||
          algo.tags.any((tag) => tag.toLowerCase().contains(q));
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          languageCode == 'ar'
              ? 'تطبيق التشفير الكلاسيكي'
              : 'Classical Crypto Lab',
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(context, '/settings'),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            decoration: InputDecoration(
              labelText: languageCode == 'ar'
                  ? 'ابحث عن خوارزمية'
                  : 'Search algorithms',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() {
              _query = value;
            }),
          ),
          const SizedBox(height: 16),
          _buildCategorySection(
            context,
            languageCode,
            AlgorithmCategory.monoAlphabetic,
            filtered,
          ),
          const SizedBox(height: 24),
          _buildCategorySection(
            context,
            languageCode,
            AlgorithmCategory.polyAlphabetic,
            filtered,
          ),
          const SizedBox(height: 24),
          _buildCategorySection(
            context,
            languageCode,
            AlgorithmCategory.modernSymmetricKeyBlock,
            filtered,
          ),
          const SizedBox(height: 24),
          _buildCategorySection(
            context,
            languageCode,
            AlgorithmCategory.asymmetric,
            filtered,
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(
    BuildContext context,
    String languageCode,
    AlgorithmCategory category,
    List<AlgorithmDefinition> algorithms,
  ) {
    final localizedTitle = category.label(languageCode);
    final categoryItems = algorithms
        .where((algo) => algo.category == category)
        .toList();
    if (categoryItems.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(localizedTitle, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        ...categoryItems.map(
          (definition) => Card(
            child: ListTile(
              title: Text(definition.name(languageCode)),
              subtitle: Text(definition.description(languageCode)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AlgorithmScreenFactory.build(definition),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
