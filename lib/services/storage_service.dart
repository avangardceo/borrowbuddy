import 'package:shared_preferences/shared_preferences.dart';
import '../models/entry.dart';

class StorageService {
  static const _debitoriKey = 'debitori_v2';
  static const _debitiKey   = 'debiti_v2';

  Future<List<Entry>> loadDebitori() => _load(_debitoriKey);
  Future<List<Entry>> loadDebiti()   => _load(_debitiKey);
  Future<void> saveDebitori(List<Entry> l) => _save(_debitoriKey, l);
  Future<void> saveDebiti(List<Entry> l)   => _save(_debitiKey, l);

  Future<List<Entry>> _load(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    return Entry.listFromJson(raw);
  }

  Future<void> _save(String key, List<Entry> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, Entry.listToJson(list));
  }
}
