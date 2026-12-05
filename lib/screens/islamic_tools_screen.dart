import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import '../data/islamic_data.dart';
import '../theme/app_theme.dart';
import '../widgets/islamic_widgets.dart';

class IslamicToolsScreen extends StatefulWidget {
  const IslamicToolsScreen({super.key});

  @override
  State<IslamicToolsScreen> createState() => _IslamicToolsScreenState();
}

class _IslamicToolsScreenState extends State<IslamicToolsScreen> {
  double _qiblaBearing = 136.0;
  String _locationStatus = '';
  String _nameSearch = '';

  @override
  void initState() {
    super.initState();
    _computeQiblaOffline();
  }

  Future<void> _computeQiblaOffline() async {
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.whileInUse ||
          perm == LocationPermission.always) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 6),
          ),
        );
        const kaabaLat = 21.4225 * math.pi / 180.0;
        const kaabaLon = 39.8262 * math.pi / 180.0;
        final lat = pos.latitude * math.pi / 180.0;
        final lon = pos.longitude * math.pi / 180.0;
        final dLon = kaabaLon - lon;
        final y = math.sin(dLon) * math.cos(kaabaLat);
        final x = math.cos(lat) * math.sin(kaabaLat) -
            math.sin(lat) * math.cos(kaabaLat) * math.cos(dLon);
        final bearing = (math.atan2(y, x) * 180.0 / math.pi + 360.0) % 360.0;

        if (mounted) {
          setState(() {
            _qiblaBearing = bearing;
            _locationStatus =
                'GPS (${pos.latitude.toStringAsFixed(2)}, ${pos.longitude.toStringAsFixed(2)})';
          });
        }
      } else {
        if (mounted) {
          setState(() => _locationStatus = 'إحداثيات افتراضية (فعّل الموقع للدقة)');
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() => _locationStatus = 'وضع عدم الاتصال (زاوية مكة التقديرية)');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final hijri = HijriCalendar.now();
    final filteredNames = IslamicData.allahNames.where((n) {
      if (_nameSearch.isEmpty) return true;
      return n.name.contains(_nameSearch) ||
          n.meaningAr.contains(_nameSearch) ||
          n.transliteration.toLowerCase().contains(_nameSearch.toLowerCase());
    }).toList();

    return IslamicBackground(
      child: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            TabBar(
              indicatorColor: AppColors.goldPrimary,
              labelColor: AppColors.goldPrimary,
              tabs: [
                Tab(
                  icon: const Icon(Icons.explore),
                  text: state.lang == 'ar' ? 'القبلة والتقويم' : 'Qibla & Hijri',
                ),
                Tab(
                  icon: const Icon(Icons.auto_awesome),
                  text: state.lang == 'ar' ? 'أسماء الله' : '99 Names',
                ),
                Tab(
                  icon: const Icon(Icons.favorite),
                  text: state.lang == 'ar' ? 'الصلاة على النبي' : 'Salawat',
                ),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              children: [
                                const Icon(Icons.calendar_month,
                                    color: AppColors.goldPrimary, size: 32),
                                const SizedBox(height: 8),
                                Text(
                                  '${hijri.hDay} ${hijri.longMonthName} ${hijri.hYear} هـ',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.goldPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('EEEE, d MMMM yyyy')
                                      .format(DateTime.now()),
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                Text(
                                  state.lang == 'ar'
                                      ? 'بوصلة القبلة (بدون إنترنت)'
                                      : 'Offline Qibla Compass',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _locationStatus,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                const SizedBox(height: 20),
                                StreamBuilder<CompassEvent>(
                                  stream: FlutterCompass.events,
                                  builder: (context, snapshot) {
                                    final heading =
                                        snapshot.data?.heading ?? 0.0;
                                    final angle = (_qiblaBearing - heading) *
                                        (math.pi / 180.0);
                                    return Column(
                                      children: [
                                        Container(
                                          width: 210,
                                          height: 210,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: AppColors.goldPrimary,
                                              width: 3,
                                            ),
                                            color: AppColors.emeraldDark
                                                .withOpacity(0.15),
                                          ),
                                          child: Transform.rotate(
                                            angle: angle,
                                            child: const Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.navigation_rounded,
                                                  size: 72,
                                                  color: AppColors.goldPrimary,
                                                ),
                                                SizedBox(height: 6),
                                                Text(
                                                  'الكعبة المشرفة',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color:
                                                        AppColors.goldPrimary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          'زاوية القبلة: ${_qiblaBearing.toStringAsFixed(1)}°',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                                const SizedBox(height: 10),
                                TextButton.icon(
                                  onPressed: _computeQiblaOffline,
                                  icon: const Icon(Icons.my_location),
                                  label: Text(state.lang == 'ar'
                                      ? 'تحديث الإحداثيات'
                                      : 'Refresh GPS'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: TextField(
                          onChanged: (v) => setState(() => _nameSearch = v),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search),
                            hintText: state.lang == 'ar'
                                ? 'ابحث في أسماء الله الحسنى...'
                                : 'Search 99 Names of Allah...',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: filteredNames.length,
                          itemBuilder: (ctx, i) {
                            final item = filteredNames[i];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: AppColors.emeraldPrimary,
                                  child: Text(
                                    '${item.number}',
                                    style: const TextStyle(
                                      color: AppColors.goldLight,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.goldPrimary,
                                  ),
                                ),
                                subtitle: Text(
                                  state.lang == 'ar'
                                      ? item.meaningAr
                                      : '${item.transliteration} - ${item.meaningEn}',
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ ﷺ',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'قال ﷺ: «مَن صلَّى عليَّ صلاةً صلَّى اللَّهُ عليهِ بِها عشرًا» (رواه مسلم)',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: AppColors.goldPrimary, fontSize: 13),
                          ),
                          const SizedBox(height: 28),
                          GestureDetector(
                            onTap: () => state.incrementSalawatDirect(),
                            child: Container(
                              width: 190,
                              height: 190,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.goldDark,
                                    AppColors.goldPrimary,
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        AppColors.goldPrimary.withOpacity(0.4),
                                    blurRadius: 20,
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '${state.salawatLifetime}',
                                    style: const TextStyle(
                                      fontSize: 42,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.darkBg,
                                    ),
                                  ),
                                  Text(
                                    state.lang == 'ar'
                                        ? 'صَلِّ عَلَى النَّبِيِّ ﷺ'
                                        : 'SEND SALAWAT ﷺ',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.darkBg,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            state.lang == 'ar'
                                ? 'صلوات اليوم: ${state.todayRecord.salawatCount}'
                                : 'Today Salawat: ${state.todayRecord.salawatCount}',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
