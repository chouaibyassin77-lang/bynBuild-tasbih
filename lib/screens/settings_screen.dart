import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final isAr = state.lang == 'ar';

    return IslamicBackground(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode,
                      color: AppColors.goldPrimary),
                  title: Text(isAr ? 'الوضع الليلي' : 'Dark Mode'),
                  value: state.isDark,
                  onChanged: state.toggleDark,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language,
                      color: AppColors.goldPrimary),
                  title: Text(isAr ? 'اللغة / Language' : 'Language / اللغة'),
                  trailing: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'ar', label: Text('العربية')),
                      ButtonSegment(value: 'en', label: Text('English')),
                    ],
                    selected: {state.lang},
                    onSelectionChanged: (s) => state.setLanguage(s.first),
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isAr ? 'لون الهوية الرئيسي' : 'Primary Theme Color',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        children: AppColors.tasbihPalette.map((c) {
                          final selected = state.accentColorValue == c.value;
                          return GestureDetector(
                            onTap: () => state.setAccentColor(c.value),
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: c,
                              child: selected
                                  ? const Icon(Icons.check,
                                      color: Colors.white, size: 18)
                                  : null,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.vibration,
                      color: AppColors.goldPrimary),
                  title: Text(isAr ? 'الاهتزاز عند التسبيح' : 'Haptic Vibration'),
                  value: state.vibrationEnabled,
                  onChanged: state.setVibration,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.volume_up,
                      color: AppColors.goldPrimary),
                  title: Text(isAr ? 'صوت النقر' : 'Tap Sound'),
                  value: state.soundEnabled,
                  onChanged: state.setSound,
                ),
                const Divider(height: 1),
                ListTile(
                  leading:
                      const Icon(Icons.flag, color: AppColors.goldPrimary),
                  title: Text(isAr ? 'الهدف اليومي للتسبيح' : 'Daily Goal'),
                  trailing: DropdownButton<int>(
                    value: [100, 300, 500, 1000, 3000].contains(state.dailyGoal)
                        ? state.dailyGoal
                        : 300,
                    items: [100, 300, 500, 1000, 3000]
                        .map((g) => DropdownMenuItem(
                              value: g,
                              child: Text('$g'),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) state.setDailyGoal(v);
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.wb_sunny_outlined,
                      color: AppColors.goldPrimary),
                  title: Text(isAr
                      ? 'تذكير أذكار الصباح (6:30 ص)'
                      : 'Morning Adhkar Reminder (6:30 AM)'),
                  value: state.morningReminder,
                  onChanged: state.toggleMorningReminder,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.nights_stay_outlined,
                      color: AppColors.goldPrimary),
                  title: Text(isAr
                      ? 'تذكير أذكار المساء (5:30 م)'
                      : 'Evening Adhkar Reminder (5:30 PM)'),
                  value: state.eveningReminder,
                  onChanged: state.toggleEveningReminder,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.upload_file,
                      color: AppColors.goldPrimary),
                  title: Text(isAr
                      ? 'تصدير نسخة احتياطية (JSON)'
                      : 'Export Backup (JSON)'),
                  onTap: () => state.exportBackup(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.download_for_offline,
                      color: AppColors.goldPrimary),
                  title: Text(isAr
                      ? 'استيراد نسخة احتياطية'
                      : 'Import Backup'),
                  onTap: () async {
                    final ok = await state.importBackup();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(ok
                              ? (isAr
                                  ? 'تم استيراد البيانات بنجاح ✓'
                                  : 'Backup restored successfully ✓')
                              : (isAr
                                  ? 'تعذر قراءة ملف النسخة الاحتياطية'
                                  : 'Failed to import backup')),
                        ),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading:
                      const Icon(Icons.delete_forever, color: Colors.redAccent),
                  title: Text(
                    isAr ? 'إعادة ضبط جميع الإحصائيات' : 'Reset All Statistics',
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(isAr ? 'تأكيد إعادة الضبط' : 'Confirm Reset'),
                        content: Text(isAr
                            ? 'هل أنت متأكد من تصفير جميع العدادات والسجلات؟'
                            : 'Are you sure you want to reset all counters and history?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(isAr ? 'إلغاء' : 'Cancel'),
                          ),
                          FilledButton(
                            onPressed: () {
                              state.resetAllStats();
                              Navigator.pop(ctx);
                            },
                            child: Text(isAr ? 'نعم، إعادة الضبط' : 'Reset'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const DeveloperFooter(),
        ],
      ),
    );
  }
}
