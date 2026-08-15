import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:nfc_card_reader/features/history/domain/scan_history_entry.dart';

class ScanHistoryStore {
  ScanHistoryStore({this.boxName = 'scan_history'});

  final String boxName;
  Box<dynamic>? _box;

  Future<void> init() async {
    _box = await Hive.openBox<dynamic>(boxName);
  }

  Box<dynamic> get box {
    final opened = _box;
    if (opened == null || !opened.isOpen) {
      throw StateError('ScanHistoryStore has not been initialized');
    }
    return opened;
  }

  Future<List<ScanHistoryEntry>> getAll() async {
    final entries =
        box.values
            .whereType<Map>()
            .map((value) => ScanHistoryEntry.fromJson(value))
            .toList()
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return entries;
  }

  Future<void> add(ScanHistoryEntry entry) async {
    await box.put(entry.id, entry.toJson());
  }

  Future<void> clear() async {
    await box.clear();
  }

  Future<bool> getDeveloperMode() async {
    final settings = await Hive.openBox<dynamic>('app_settings');
    return settings.get('developer_mode', defaultValue: false) as bool;
  }

  Future<void> setDeveloperMode(bool enabled) async {
    final settings = await Hive.openBox<dynamic>('app_settings');
    await settings.put('developer_mode', enabled);
  }
}
