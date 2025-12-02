import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/operation_record.dart';
import 'settings_provider.dart';

final historyServiceProvider = Provider<HistoryService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return HistoryService(prefs);
});

final historyControllerProvider = StateNotifierProvider.family<
    HistoryController, List<OperationRecord>, String>((ref, algorithmId) {
  final service = ref.watch(historyServiceProvider);
  return HistoryController(algorithmId, service);
});

class HistoryController extends StateNotifier<List<OperationRecord>> {
  HistoryController(this.algorithmId, this._service) : super([]) {
    _load();
  }

  final String algorithmId;
  final HistoryService _service;

  Future<void> _load() async {
    state = await _service.readHistory(algorithmId);
  }

  Future<void> addRecord(OperationRecord record) async {
    final updated = [record, ...state].take(20).toList();
    state = updated;
    await _service.writeHistory(algorithmId, updated);
  }

  Future<void> clear() async {
    state = [];
    await _service.clearHistory(algorithmId);
  }
}

class HistoryService {
  HistoryService(this._prefs);

  final SharedPreferences _prefs;
  static const _prefix = 'history_';

  Future<List<OperationRecord>> readHistory(String algorithmId) async {
    final raw = _prefs.getString('$_prefix$algorithmId');
    return OperationRecord.decodeList(raw);
  }

  Future<void> writeHistory(
    String algorithmId,
    List<OperationRecord> entries,
  ) async {
    await _prefs.setString(
      '$_prefix$algorithmId',
      OperationRecord.encodeList(entries),
    );
  }

  Future<void> clearHistory(String algorithmId) async {
    await _prefs.remove('$_prefix$algorithmId');
  }

  Future<void> clearAll() async {
    final keys = _prefs.getKeys().where((key) => key.startsWith(_prefix));
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }
}

