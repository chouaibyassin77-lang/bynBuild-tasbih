import 'dart:convert';

class TasbihItem {
  final String id;
  final String titleAr;
  final String titleEn;
  final String subtitle;
  final int target;
  final int count;
  final int totalCount;
  final int colorValue;
  final bool isCustom;

  TasbihItem({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    this.subtitle = '',
    required this.target,
    this.count = 0,
    this.totalCount = 0,
    required this.colorValue,
    this.isCustom = false,
  });

  TasbihItem copyWith({
    String? titleAr,
    String? titleEn,
    String? subtitle,
    int? target,
    int? count,
    int? totalCount,
    int? colorValue,
  }) {
    return TasbihItem(
      id: id,
      titleAr: titleAr ?? this.titleAr,
      titleEn: titleEn ?? this.titleEn,
      subtitle: subtitle ?? this.subtitle,
      target: target ?? this.target,
      count: count ?? this.count,
      totalCount: totalCount ?? this.totalCount,
      colorValue: colorValue ?? this.colorValue,
      isCustom: isCustom,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'titleAr': titleAr,
        'titleEn': titleEn,
        'subtitle': subtitle,
        'target': target,
        'count': count,
        'totalCount': totalCount,
        'colorValue': colorValue,
        'isCustom': isCustom,
      };

  factory TasbihItem.fromJson(Map<String, dynamic> json) => TasbihItem(
        id: json['id'] ?? '',
        titleAr: json['titleAr'] ?? '',
        titleEn: json['titleEn'] ?? '',
        subtitle: json['subtitle'] ?? '',
        target: json['target'] ?? 33,
        count: json['count'] ?? 0,
        totalCount: json['totalCount'] ?? 0,
        colorValue: json['colorValue'] ?? 0xFF0B533E,
        isCustom: json['isCustom'] ?? false,
      );
}

class DhikrItem {
  final String id;
  final String category;
  final String text;
  final int repeat;
  final String virtue;
  final String source;

  const DhikrItem({
    required this.id,
    required this.category,
    required this.text,
    required this.repeat,
    required this.virtue,
    required this.source,
  });
}

class AllahName {
  final int number;
  final String name;
  final String transliteration;
  final String meaningAr;
  final String meaningEn;

  const AllahName({
    required this.number,
    required this.name,
    required this.transliteration,
    required this.meaningAr,
    required this.meaningEn,
  });
}

class DailyRecord {
  final String date;
  final int totalTasbih;
  final int istighfarCount;
  final int salawatCount;
  final int completedAdhkar;
  final int goal;

  DailyRecord({
    required this.date,
    this.totalTasbih = 0,
    this.istighfarCount = 0,
    this.salawatCount = 0,
    this.completedAdhkar = 0,
    this.goal = 300,
  });

  DailyRecord copyWith({
    int? totalTasbih,
    int? istighfarCount,
    int? salawatCount,
    int? completedAdhkar,
    int? goal,
  }) {
    return DailyRecord(
      date: date,
      totalTasbih: totalTasbih ?? this.totalTasbih,
      istighfarCount: istighfarCount ?? this.istighfarCount,
      salawatCount: salawatCount ?? this.salawatCount,
      completedAdhkar: completedAdhkar ?? this.completedAdhkar,
      goal: goal ?? this.goal,
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date,
        'totalTasbih': totalTasbih,
        'istighfarCount': istighfarCount,
        'salawatCount': salawatCount,
        'completedAdhkar': completedAdhkar,
        'goal': goal,
      };

  factory DailyRecord.fromJson(Map<String, dynamic> json) => DailyRecord(
        date: json['date'] ?? '',
        totalTasbih: json['totalTasbih'] ?? 0,
        istighfarCount: json['istighfarCount'] ?? 0,
        salawatCount: json['salawatCount'] ?? 0,
        completedAdhkar: json['completedAdhkar'] ?? 0,
        goal: json['goal'] ?? 300,
      );

  static String encodeMap(Map<String, DailyRecord> map) =>
      jsonEncode(map.map((k, v) => MapEntry(k, v.toJson())));

  static Map<String, DailyRecord> decodeMap(String raw) {
    if (raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((k, v) => MapEntry(k, DailyRecord.fromJson(v)));
  }
}
