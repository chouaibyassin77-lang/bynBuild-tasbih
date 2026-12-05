import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_widgets.dart';

class DailyDashboardScreen extends StatelessWidget {
  const DailyDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final today = state.todayRecord;
    final goal = state.dailyGoal > 0 ? state.dailyGoal : 300;
    final ratio = (today.totalTasbih / goal).clamp(0.0, 1.0);
    final percent = (ratio * 100).toInt();
    final best = state.bestDayRecord;

    final badges = [
      {
        'title': state.lang == 'ar' ? 'بداية النور (100)' : 'First Light (100)',
        'unlocked': state.lifetimeTotal >= 100,
        'icon': Icons.wb_sunny_rounded,
      },
      {
        'title': state.lang == 'ar' ? 'الذاكر المثابر (1,000)' : 'Steadfast (1,000)',
        'unlocked': state.lifetimeTotal >= 1000,
        'icon': Icons.star_rounded,
      },
      {
        'title': state.lang == 'ar' ? 'محب النبي ﷺ (500 صلاة)' : 'Salawat Lover (500)',
        'unlocked': state.salawatLifetime >= 500,
        'icon': Icons.favorite_rounded,
      },
      {
        'title': state.lang == 'ar' ? 'نجم الذكر (10,000)' : 'Dhikr Master (10,000)',
        'unlocked': state.lifetimeTotal >= 10000,
        'icon': Icons.workspace_premium_rounded,
      },
    ];

    return IslamicBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.emeraldDark, AppColors.emeraldPrimary],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.goldPrimary, width: 1.4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.mosque_rounded,
                          color: AppColors.goldPrimary, size: 26),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          ratio >= 1.0
                              ? (state.lang == 'ar'
                                  ? 'أحسنت! لقد أتممت هدفك اليومي بنجاح 🎉'
                                  : 'Well done! You completed your daily goal 🎉')
                              : (state.lang == 'ar'
                                  ? 'ابدأ يومك بذكر الله 🌿'
                                  : 'Start your day with the remembrance of Allah 🌿'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        state.lang == 'ar'
                            ? 'الهدف اليومي: ${today.totalTasbih} / $goal'
                            : 'Daily Goal: ${today.totalTasbih} / $goal',
                        style: const TextStyle(
                            color: AppColors.goldLight, fontSize: 13),
                      ),
                      Text(
                        '$percent%',
                        style: const TextStyle(
                          color: AppColors.goldPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: ratio),
                    duration: const Duration(milliseconds: 500),
                    builder: (_, value, __) => ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: value,
                        minHeight: 12,
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.goldPrimary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.55,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                _metricCard(
                  state.lang == 'ar' ? 'تسبيحات اليوم' : 'Today Tasbih',
                  '${today.totalTasbih}',
                  Icons.fingerprint,
                ),
                _metricCard(
                  state.lang == 'ar' ? 'مرات الاستغفار' : 'Istighfar Today',
                  '${today.istighfarCount}',
                  Icons.volunteer_activism,
                ),
                _metricCard(
                  state.lang == 'ar' ? 'الصلاة على النبي ﷺ' : 'Salawat Today',
                  '${today.salawatCount}',
                  Icons.auto_awesome,
                ),
                _metricCard(
                  state.lang == 'ar' ? 'الأذكار المكتملة' : 'Completed Adhkar',
                  '${today.completedAdhkar}',
                  Icons.check_circle_outline,
                ),
              ],
            ),
            const SizedBox(height: 14),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _summaryCol(
                          state.lang == 'ar' ? 'الإجمالي الكلي' : 'Lifetime',
                          '${state.lifetimeTotal}',
                        ),
                        _summaryCol(
                          state.lang == 'ar' ? 'الأسبوعي' : 'Weekly',
                          '${state.weeklyTotal}',
                        ),
                        _summaryCol(
                          state.lang == 'ar' ? 'الشهري' : 'Monthly',
                          '${state.monthlyTotal}',
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.emoji_events,
                            color: AppColors.goldPrimary),
                        const SizedBox(width: 8),
                        Text(
                          best != null && best.totalTasbih > 0
                              ? (state.lang == 'ar'
                                  ? 'أفضل يوم: ${best.totalTasbih} تسبيحة (${best.date})'
                                  : 'Best Day: ${best.totalTasbih} (${best.date})')
                              : (state.lang == 'ar'
                                  ? 'ابدأ التسبيح لتسجيل أفضل يوم لك!'
                                  : 'Start counting to set your best day!'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      state.lang == 'ar'
                          ? 'إحصائيات آخر 7 أيام'
                          : 'Last 7 Days Progress',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 170,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: false),
                          titlesData: FlTitlesData(
                            leftTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (val, _) {
                                  final day = DateTime.now().subtract(
                                      Duration(days: 6 - val.toInt()));
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      DateFormat('MM/dd').format(day),
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          barGroups: List.generate(7, (i) {
                            final day = DateTime.now()
                                .subtract(Duration(days: 6 - i));
                            final key = DateFormat('yyyy-MM-dd').format(day);
                            final count =
                                (state.dailyHistory[key]?.totalTasbih ?? 0)
                                    .toDouble();
                            return BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: count,
                                  color: AppColors.goldPrimary,
                                  width: 16,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Text(
              state.lang == 'ar' ? 'الإنجازات والأوسمة' : 'Achievements & Badges',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 2.3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: badges.map((b) {
                final unlocked = b['unlocked'] as bool;
                return Card(
                  color: unlocked
                      ? AppColors.emeraldPrimary.withOpacity(0.2)
                      : null,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        Icon(
                          b['icon'] as IconData,
                          color: unlocked ? AppColors.goldPrimary : Colors.grey,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            b['title'] as String,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: unlocked ? null : Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 16),
            Text(
              state.lang == 'ar' ? 'سجل الإنجازات اليومية' : 'Daily History Log',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...(state.dailyHistory.values.toList()
                  ..sort((a, b) => b.date.compareTo(a.date)))
                .take(10)
                .map((rec) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(Icons.calendar_today,
                            color: AppColors.goldPrimary),
                        title: Text(rec.date,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          state.lang == 'ar'
                              ? 'استغفار: ${rec.istighfarCount} | صلاة على النبي: ${rec.salawatCount}'
                              : 'Istighfar: ${rec.istighfarCount} | Salawat: ${rec.salawatCount}',
                        ),
                        trailing: Text(
                          '${rec.totalTasbih}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.goldPrimary,
                          ),
                        ),
                      ),
                    )),
          ],
        ),
      ),
    );
  }

  Widget _metricCard(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: AppColors.goldPrimary),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.goldPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryCol(String label, String val) {
    return Column(
      children: [
        Text(
          val,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.goldPrimary,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
