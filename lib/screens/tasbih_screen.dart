import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_widgets.dart';

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 110),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.93).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _onTapTasbih() async {
    final state = AppStateScope.of(context);
    _pulseCtrl.forward().then((_) => _pulseCtrl.reverse());
    final reached = await state.incrementTasbih();
    if (reached && mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.emeraldPrimary,
          content: Text(
            state.lang == 'ar'
                ? 'ما شاء الله! أتممت هدف التسبيح (${state.activeTasbih.target}) ✨'
                : 'MashaAllah! Target (${state.activeTasbih.target}) completed ✨',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }
  }

  void _showAddTasbihDialog() {
    final state = AppStateScope.of(context);
    final arCtrl = TextEditingController();
    final enCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '33');
    int selectedColor = AppColors.tasbihPalette.first.value;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                state.lang == 'ar' ? 'إنشاء مسبحة مخصصة' : 'Create Custom Tasbih',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: arCtrl,
                decoration: InputDecoration(
                  labelText: state.lang == 'ar' ? 'نص الذكر (بالعربية)' : 'Dhikr Text (Arabic)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: enCtrl,
                decoration: InputDecoration(
                  labelText: state.lang == 'ar' ? 'الترجمة أو الوصف (اختياري)' : 'Transliteration (Optional)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: targetCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: state.lang == 'ar' ? 'العدد المستهدف' : 'Target Count',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                children: AppColors.tasbihPalette.map((c) {
                  final isSel = c.value == selectedColor;
                  return GestureDetector(
                    onTap: () => setModalState(() => selectedColor = c.value),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: c,
                      child: isSel
                          ? const Icon(Icons.check, color: Colors.white, size: 18)
                          : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () {
                  if (arCtrl.text.trim().isEmpty) return;
                  final t = int.tryParse(targetCtrl.text.trim()) ?? 33;
                  state.addCustomTasbih(
                    titleAr: arCtrl.text.trim(),
                    titleEn: enCtrl.text.trim(),
                    target: t > 0 ? t : 33,
                    colorValue: selectedColor,
                  );
                  Navigator.pop(ctx);
                },
                icon: const Icon(Icons.add_circle_outline),
                label: Text(state.lang == 'ar' ? 'حفظ المسبحة' : 'Save Tasbih'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTargetEditDialog(TasbihItem item) {
    final state = AppStateScope.of(context);
    final ctrl = TextEditingController(text: item.target.toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(state.lang == 'ar' ? 'تحديد الهدف' : 'Set Target'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 8,
              children: [33, 99, 100, 500, 1000].map((preset) {
                return ActionChip(
                  label: Text('$preset'),
                  onPressed: () {
                    state.updateTasbihTarget(item.id, preset);
                    Navigator.pop(ctx);
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: state.lang == 'ar' ? 'عدد مخصص' : 'Custom Number',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(state.lang == 'ar' ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final val = int.tryParse(ctrl.text.trim());
              if (val != null && val > 0) {
                state.updateTasbihTarget(item.id, val);
              }
              Navigator.pop(ctx);
            },
            child: Text(state.lang == 'ar' ? 'تأكيد' : 'Confirm'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final current = state.activeTasbih;
    final cardColor = Color(current.colorValue);
    final progress = current.target > 0
        ? (current.count % current.target == 0 && current.count > 0
            ? 1.0
            : (current.count % current.target) / current.target)
        : 0.0;
    final rounds = current.target > 0 ? (current.count ~/ current.target) : 0;

    return IslamicBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: state.tasbihat.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (ctx, i) {
                        final item = state.tasbihat[i];
                        final selected = item.id == current.id;
                        return ChoiceChip(
                          selected: selected,
                          selectedColor: Color(item.colorValue),
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : null,
                            fontWeight: FontWeight.bold,
                          ),
                          label: Text(
                            state.lang == 'ar' ? item.titleAr : item.titleEn,
                          ),
                          onSelected: (_) => state.setActiveTasbih(item.id),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _showAddTasbihDialog,
                  tooltip: state.lang == 'ar' ? 'مسبحة جديدة' : 'New Tasbih',
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [cardColor, AppColors.emeraldDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.goldPrimary, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: cardColor.withOpacity(0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          state.lang == 'ar'
                              ? 'الدورات المكتملة: $rounds'
                              : 'Rounds: $rounds',
                          style: const TextStyle(
                              color: AppColors.goldLight, fontSize: 12),
                        ),
                      ),
                      Row(
                        children: [
                          if (current.isCustom)
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.white70, size: 20),
                              onPressed: () =>
                                  state.deleteCustomTasbih(current.id),
                            ),
                          IconButton(
                            icon: const Icon(Icons.share,
                                color: AppColors.goldLight, size: 20),
                            onPressed: () => Share.share(
                              '${current.titleAr}\n(${current.subtitle})\n- CHOUAIB TASBIH',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    current.titleAr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.5,
                    ),
                  ),
                  if (current.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      current.subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.goldLight,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statPill(
                        state.lang == 'ar' ? 'الهدف' : 'Target',
                        '${current.target}',
                      ),
                      _statPill(
                        state.lang == 'ar' ? 'إجمالي هذه المسبحة' : 'Item Total',
                        '${current.totalCount}',
                      ),
                      _statPill(
                        state.lang == 'ar' ? 'إجمالي اليوم' : 'Today',
                        '${state.todayRecord.totalTasbih}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),

            ScaleTransition(
              scale: _scaleAnim,
              child: GestureDetector(
                onTap: _onTapTasbih,
                child: SizedBox(
                  width: 245,
                  height: 245,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 245,
                        height: 245,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 10,
                          backgroundColor:
                              AppColors.goldPrimary.withOpacity(0.18),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.goldPrimary),
                        ),
                      ),
                      Container(
                        width: 212,
                        height: 212,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const RadialGradient(
                            colors: [
                              AppColors.emeraldLight,
                              AppColors.emeraldDark,
                            ],
                          ),
                          border: Border.all(
                              color: AppColors.goldPrimary, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.goldPrimary.withOpacity(0.28),
                              blurRadius: 22,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${current.count}',
                              style: const TextStyle(
                                fontSize: 54,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '/ ${current.target}',
                              style: const TextStyle(
                                fontSize: 16,
                                color: AppColors.goldLight,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              state.lang == 'ar' ? 'اضغط للتسبيح' : 'TAP TO COUNT',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white.withOpacity(0.75),
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                OutlinedButton.icon(
                  onPressed: () => state.resetCurrentTasbih(),
                  icon: const Icon(Icons.refresh),
                  label: Text(state.lang == 'ar' ? 'تصفير' : 'Reset'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _showTargetEditDialog(current),
                  icon: const Icon(Icons.flag_outlined),
                  label: Text(state.lang == 'ar' ? 'الهدف' : 'Target'),
                ),
                IconButton.filledTonal(
                  onPressed: () =>
                      state.setVibration(!state.vibrationEnabled),
                  icon: Icon(state.vibrationEnabled
                      ? Icons.vibration
                      : Icons.smartphone),
                  tooltip: 'Vibration',
                ),
                IconButton.filledTonal(
                  onPressed: () => state.setSound(!state.soundEnabled),
                  icon: Icon(state.soundEnabled
                      ? Icons.volume_up
                      : Icons.volume_off),
                  tooltip: 'Sound',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statPill(String label, String val) {
    return Column(
      children: [
        Text(val,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }
}
