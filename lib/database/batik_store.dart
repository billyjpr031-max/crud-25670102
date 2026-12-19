import 'package:flutter/foundation.dart';

import '../app_session.dart';
import '../models/batik.dart';
import 'database_helper.dart';

final batikNotifier = ValueNotifier<List<Batik>>([]);
final favoriteNotifier = ValueNotifier<Set<int>>({});

class BatikStore {
  static final _db = DatabaseHelper.instance;

  static Future<void> load() async {
    final data = await _db.getAllBatik();
    batikNotifier.value = data;
    final ids = data.map((batik) => batik.id).toSet();
    favoriteNotifier.value = favoriteNotifier.value.intersection(ids);
  }

  static Future<void> add(Batik batik) async {
    if (!AppSession.isAdmin) throw StateError('Akses admin diperlukan.');
    await _db.insertBatik(batik);
    await load();
  }

  static Future<void> update(Batik batik) async {
    if (!AppSession.isAdmin) throw StateError('Akses admin diperlukan.');
    final affected = await _db.updateBatik(batik);
    if (affected == 0) throw StateError('Data batik tidak ditemukan.');
    await load();
  }

  static Future<void> delete(int id) async {
    if (!AppSession.isAdmin) throw StateError('Akses admin diperlukan.');
    final affected = await _db.deleteBatik(id);
    if (affected == 0) throw StateError('Data batik tidak ditemukan.');
    await load();
  }
}
