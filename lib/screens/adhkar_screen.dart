import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../data/islamic_data.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_widgets.dart';

class AdhkarScreen extends StatefulWidget {
  const AdhkarScreen({super.key});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  String selectedCategory = 'morning';

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final items = IslamicData.adhkarList
        .where((d) => d.category == selectedCategory)
        .toList();

    return IslamicBackground(
      child: Column(
        children: [
          Container(
            height: 56,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: IslamicData.categories.entries.map((entry) {
                final isSelected = entry.key == selectedCategory;
                final label = state.lang == 'ar'
                    ? entry.value['ar']!
                    : entry.value['en']!;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    selected: isSelected,
                    selectedColor: AppColors.emeraldPrimary,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : null,
                      fontWeight: FontWeight.bold,
                    ),
                    label: Text(label),
                    onSelected: (_) =>
                        setState(() => selectedCategory = entry.key),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: items.length,
              itemBuilder: (ctx, i) {
                final DhikrItem dhikr = items[i];
                final currentCount = state.dhikrProgress[dhikr.id] ?? 0;
                final isDone = currentCount >= dhikr.repeat;

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: isDone ? null : () => state.tapDhikr(dhikr),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.goldPrimary.withOpacity(0.18),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  dhikr.source,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.goldDark,
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.refresh, size: 20),
                                    onPressed: () =>
                                        state.resetDhikrProgress(dhikr.id),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.share, size: 20),
                                    onPressed: () => Share.share(
                                      '${dhikr.text}\n\nالفضل: ${dhikr.virtue}\nالمصدر: ${dhikr.source}\n\nتطبيق CHOUAIB TASBIH',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            dhikr.text,
                            style: const TextStyle(
                              fontSize: 19,
                              height: 1.75,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.emeraldPrimary.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.menu_book_rounded,
                                    size: 18, color: AppColors.goldPrimary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    dhikr.virtue,
                                    style: const TextStyle(fontSize: 12.5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 10, horizontal: 16),
                            decoration: BoxDecoration(
                              color: isDone
                                  ? AppColors.emeraldPrimary
                                  : AppColors.goldPrimary.withOpacity(0.22),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  isDone
                                      ? (state.lang == 'ar'
                                          ? 'تم إكمال الذكر ✓'
                                          : 'Completed ✓')
                                      : (state.lang == 'ar'
                                          ? 'اضغط للعد'
                                          : 'Tap to Count'),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isDone ? Colors.white : null,
                                  ),
                                ),
                                Text(
                                  '$currentCount / ${dhikr.repeat}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: isDone
                                        ? AppColors.goldLight
                                        : AppColors.goldDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
