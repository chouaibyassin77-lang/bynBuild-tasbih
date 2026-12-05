import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/islamic_data.dart';
import '../models/models.dart';
import 'notification_service.dart';

class AppState extends ChangeNotifier {
  late SharedPreferences _prefs;
  bool isLoaded = false;

  bool isDark = true;
  String lang = 'ar';
  int accentColorValue = 0xFF0B533E;
  bool vibrationEnabled = true;
  bool soundEnabled = true;
  int dailyGoal = 300;
  bool morningReminder = false;
  bool eveningReminder = false;

  List<TasbihItem> tasbihat = [];
  String activeTasbihId = 'subhan_allah';
  int lifetimeTotal = 0;
  int salawatLifetime = 0;
  Map<String, DailyRecord> dailyHistory = {};
  Map<String, int> dhikrProgress = {};

  String get todayKey => DateFormat('yyyy-MM-dd').format(DateTime.now());

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    isDark = _prefs.getBool('isDark') ?? true;
    lang = _prefs.getString('lang') ?? 'ar';
    accentColorValue = _prefs.getInt('accentColorValue') ?? 0xFF0B533E;
    vibrationEnabled = _prefs.getBool('vibrationEnabled') ?? true;
    soundEnabled = _prefs.getBool('soundEnabled') ?? true;
    dailyGoal = _prefs.getInt('dailyGoal') ?? 300;
    morningReminder = _prefs.getBool('morningReminder') ?? false;
    eveningReminder = _prefs.getBool('eveningReminder') ?? false;

    lifetimeTotal = _prefs.getInt('lifetimeTotal') ?? 0;
    salawatLifetime = _prefs.getInt('salawatLifetime') ?? 0;
    activeTasbihId = _prefs.getString('activeTasbihId') ?? 'subhan_allah';

    final rawTasbihat = _prefs.getString('tasbihat');
    if (rawTasbihat != null && rawTasbihat.isNotEmpty) {
      final list = jsonDecode(rawTasbihat) as List<dynamic>;
      tasbihat = list.map((e) => TasbihItem.fromJson(e)).toList();
    } else {
      tasbihat = IslamicData.defaultTasbihat;
    }

    final rawHistory = _prefs.getString('dailyHistory') ?? '';
    dailyHistory = DailyRecord.decodeMap(rawHistory);

    final savedProgressDate = _prefs.getString('dhikrProgressDate') ?? '';
    if (savedProgressDate == todayKey) {
      final rawDp = _prefs.getString('dhikrProgress');
      if (rawDp != null) {
        dhikrProgress = Map<String, int>.from(jsonDecode(rawDp));
      }
    } else {
      dhikrProgress = {};
      await _prefs.setString('dhikrProgressDate', todayKey);
      await _prefs.setString('dhikrProgress', '{}');
    }

    _ensureTodayRecord();
    isLoaded = true;
    notifyListeners();
  }

  void _ensureTodayRecord() {
    if (!dailyHistory.containsKey(todayKey)) {
      dailyHistory[todayKey] = DailyRecord(date: todayKey, goal: dailyGoal);
      _saveHistory();
    }
  }

  DailyRecord get todayRecord {
    _ensureTodayRecord();
    return dailyHistory[todayKey]!;
  }

  TasbihItem get activeTasbih {
    return tasbihat.firstWhere(
      (t) => t.id == activeTasbihId,
      orElse: () => tasbihat.first,
    );
  }

  void setActiveTasbih(String id) {
    activeTasbihId = id;
    _prefs.setString('activeTasbihId', id);
    notifyListeners();
  }

  Future<void> triggerFeedback({bool milestone = false}) async {
    if (vibrationEnabled) {
      if (milestone) {
        await HapticFeedback.heavyImpact();
      } else {
        await HapticFeedback.lightImpact();
      }
    }
    if (soundEnabled) {
      await SystemSound.play(SystemSoundType.click);
    }
  }

  Future<bool> incrementTasbih([String? specificId]) async {
    final targetId = specificId ?? activeTasbihId;
    final idx = tasbihat.indexWhere((t) => t.id == targetId);
    if (idx == -1) return false;

    final item = tasbihat[idx];
    final nextCount = item.count + 1;
    final reachedTarget = nextCount == item.target;

    tasbihat[idx] = item.copyWith(
      count: nextCount,
      totalCount: item.totalCount + 1,
    );

    lifetimeTotal += 1;
    final isIstighfar = item.id.contains('astaghfir') ||
        item.titleAr.contains('أستغفر') ||
        item.titleAr.contains('أَسْتَغْفِرُ');
    final isSalawat = item.id.contains('salawat') ||
        item.titleAr.contains('صل') ||
        item.titleAr.contains('صَلِّ');

    if (isSalawat) {
      salawatLifetime += 1;
      await _prefs.setInt('salawatLifetime', salawatLifetime);
    }

    final rec = todayRecord;
    dailyHistory[todayKey] = rec.copyWith(
      totalTasbih: rec.totalTasbih + 1,
      istighfarCount: rec.istighfarCount + (isIstighfar ? 1 : 0),
      salawatCount: rec.salawatCount + (isSalawat ? 1 : 0),
      goal: dailyGoal,
    );

    await triggerFeedback(milestone: reachedTarget);
    await _saveAllCounters();
    notifyListeners();
    return reachedTarget;
  }

  Future<void> incrementSalawatDirect() async {
    lifetimeTotal += 1;
    salawatLifetime += 1;
    final rec = todayRecord;
    dailyHistory[todayKey] = rec.copyWith(
      totalTasbih: rec.totalTasbih + 1,
      salawatCount: rec.salawatCount + 1,
      goal: dailyGoal,
    );
    await _prefs.setInt('salawatLifetime', salawatLifetime);
    await triggerFeedback();
    await _saveAllCounters();
    notifyListeners();
  }

  Future<void> resetCurrentTasbih([String? specificId]) async {
    final targetId = specificId ?? activeTasbihId;
    final idx = tasbihat.indexWhere((t) => t.id == targetId);
    if (idx == -1) return;
    tasbihat[idx] = tasbihat[idx].copyWith(count: 0);
    await _saveTasbihat();
    notifyListeners();
  }

  Future<void> updateTasbihTarget(String id, int newTarget) async {
    final idx = tasbihat.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    tasbihat[idx] = tasbihat[idx].copyWith(target: newTarget);
    await _saveTasbihat();
    notifyListeners();
  }

  Future<void> addCustomTasbih({
    required String titleAr,
    required String titleEn,
    required int target,
    required int colorValue,
  }) async {
    final newItem = TasbihItem(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      titleAr: titleAr,
      titleEn: titleEn.isEmpty ? titleAr : titleEn,
      subtitle: 'مسبحة مخصصة',
      target: target,
      colorValue: colorValue,
      isCustom: true,
    );
    tasbihat.add(newItem);
    activeTasbihId = newItem.id;
    await _prefs.setString('activeTasbihId', activeTasbihId);
    await _saveTasbihat();
    notifyListeners();
  }

  Future<void> deleteCustomTasbih(String id) async {
    tasbihat.removeWhere((t) => t.id == id && t.isCustom);
    if (activeTasbihId == id && tasbihat.isNotEmpty) {
      activeTasbihId = tasbihat.first.id;
      await _prefs.setString('activeTasbihId', activeTasbihId);
    }
    await _saveTasbihat();
    notifyListeners();
  }

  Future<void> tapDhikr(DhikrItem dhikr) async {
    final current = dhikrProgress[dhikr.id] ?? 0;
    if (current >= dhikr.repeat) return;

    final next = current + 1;
    dhikrProgress[dhikr.id] = next;
    final completedNow = next == dhikr.repeat;

    lifetimeTotal += 1;
    final rec = todayRecord;
    dailyHistory[todayKey] = rec.copyWith(
      totalTasbih: rec.totalTasbih + 1,
      completedAdhkar: rec.completedAdhkar + (completedNow ? 1 : 0),
      istighfarCount:
          rec.istighfarCount + (dhikr.category == 'istighfar' ? 1 : 0),
      salawatCount: rec.salawatCount + (dhikr.category == 'salawat' ? 1 : 0),
      goal: dailyGoal,
    );

    if (dhikr.category == 'salawat') {
      salawatLifetime += 1;
      await _prefs.setInt('salawatLifetime', salawatLifetime);
    }

    await triggerFeedback(milestone: completedNow);
    await _prefs.setString('dhikrProgressDate', todayKey);
    await _prefs.setString('dhikrProgress', jsonEncode(dhikrProgress));
    await _saveAllCounters();
    notifyListeners();
  }

  Future<void> resetDhikrProgress(String id) async {
    dhikrProgress[id] = 0;
    await _prefs.setString('dhikrProgress', jsonEncode(dhikrProgress));
    notifyListeners();
  }

  DailyRecord? get bestDayRecord {
    if (dailyHistory.isEmpty) return null;
    DailyRecord? best;
    for (final rec in dailyHistory.values) {
      if (best == null || rec.totalTasbih > best.totalTasbih) {
        best = rec;
      }
    }
    return best;
  }

  int get weeklyTotal {
    final now = DateTime.now();
    int sum = 0;
    for (int i = 0; i < 7; i++) {
      final k = DateFormat('yyyy-MM-dd').format(now.subtract(Duration(days: i)));
      sum += dailyHistory[k]?.totalTasbih ?? 0;
    }
    return sum;
  }

  int get monthlyTotal {
    final now = DateTime.now();
    int sum = 0;
    for (int i = 0; i < 30; i++) {
      final k = DateFormat('yyyy-MM-dd').format(now.subtract(Duration(days: i)));
      sum += dailyHistory[k]?.totalTasbih ?? 0;
    }
    return sum;
  }

  Future<void> toggleDark(bool val) async {
    isDark = val;
    await _prefs.setBool('isDark', val);
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    lang = code;
    await _prefs.setString('lang', code);
    notifyListeners();
  }

  Future<void> setAccentColor(int colorVal) async {
    accentColorValue = colorVal;
    await _prefs.setInt('accentColorValue', colorVal);
    notifyListeners();
  }

  Future<void> setVibration(bool val) async {
    vibrationEnabled = val;
    await _prefs.setBool('vibrationEnabled', val);
    notifyListeners();
  }

  Future<void> setSound(bool val) async {
    soundEnabled = val;
    await _prefs.setBool('soundEnabled', val);
    notifyListeners();
  }

  Future<void> setDailyGoal(int goal) async {
    dailyGoal = goal;
    dailyHistory[todayKey] = todayRecord.copyWith(goal: goal);
    await _prefs.setInt('dailyGoal', goal);
    await _saveHistory();
    notifyListeners();
  }

  Future<void> toggleMorningReminder(bool val) async {
    morningReminder = val;
    await _prefs.setBool('morningReminder', val);
    await NotificationService().scheduleDailyReminder(
      id: 101,
      title: 'CHOUAIB TASBIH - أذكار الصباح',
      body: 'ابدأ يومك بذكر الله وطمأنينة القلب',
      hour: 6,
      minute: 30,
      enabled: val,
    );
    notifyListeners();
  }

  Future<void> toggleEveningReminder(bool val) async {
    eveningReminder = val;
    await _prefs.setBool('eveningReminder', val);
    await NotificationService().scheduleDailyReminder(
      id: 102,
      title: 'CHOUAIB TASBIH - أذكار المساء',
      body: 'حصّن نفسك بأذكار المساء المباركة',
      hour: 17,
      minute: 30,
      enabled: val,
    );
    notifyListeners();
  }

  Future<void> exportBackup() async {
    final payload = {
      'app': 'CHOUAIB TASBIH',
      'developer': 'Chouaib',
      'exportedAt': DateTime.now().toIso8601String(),
      'lifetimeTotal': lifetimeTotal,
      'salawatLifetime': salawatLifetime,
      'dailyGoal': dailyGoal,
      'tasbihat': tasbihat.map((e) => e.toJson()).toList(),
      'dailyHistory': dailyHistory.map((k, v) => MapEntry(k, v.toJson())),
    };
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/chouaib_tasbih_backup.json');
    await file.writeAsString(const JsonEncoder.withIndent('  ').convert(payload));
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'نسخة احتياطية لتطبيق CHOUAIB TASBIH',
    );
  }

  Future<bool> importBackup() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (result == null || result.files.single.path == null) return false;
      final file = File(result.files.single.path!);
      final content = await file.readAsString();
      final data = jsonDecode(content) as Map<String, dynamic>;

      if (data['app'] != 'CHOUAIB TASBIH') return false;

      lifetimeTotal = data['lifetimeTotal'] ?? lifetimeTotal;
      salawatLifetime = data['salawatLifetime'] ?? salawatLifetime;
      dailyGoal = data['dailyGoal'] ?? dailyGoal;

      if (data['tasbihat'] != null) {
        tasbihat = (data['tasbihat'] as List<dynamic>)
            .map((e) => TasbihItem.fromJson(e))
            .toList();
      }
      if (data['dailyHistory'] != null) {
        final rawHist = data['dailyHistory'] as Map<String, dynamic>;
        dailyHistory =
            rawHist.map((k, v) => MapEntry(k, DailyRecord.fromJson(v)));
      }
      _ensureTodayRecord();
      await _saveAllCounters();
      await _prefs.setInt('salawatLifetime', salawatLifetime);
      await _prefs.setInt('dailyGoal', dailyGoal);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> resetAllStats() async {
    lifetimeTotal = 0;
    salawatLifetime = 0;
    dailyHistory.clear();
    dhikrProgress.clear();
    tasbihat = IslamicData.defaultTasbihat;
    activeTasbihId = tasbihat.first.id;
    _ensureTodayRecord();
    await _prefs.setInt('salawatLifetime', 0);
    await _prefs.setString('dhikrProgress', '{}');
    await _saveAllCounters();
    notifyListeners();
  }

  Future<void> _saveTasbihat() async {
    await _prefs.setString(
      'tasbihat',
      jsonEncode(tasbihat.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _saveHistory() async {
    await _prefs.setString('dailyHistory', DailyRecord.encodeMap(dailyHistory));
  }

  Future<void> _saveAllCounters() async {
    await _prefs.setInt('lifetimeTotal', lifetimeTotal);
    await _saveTasbihat();
    await _saveHistory();
  }
}
