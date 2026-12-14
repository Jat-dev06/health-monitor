import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'appointments.dart';
import 'emergency.dart';
import 'l10n.dart';
import 'meds.dart';
import 'notifications.dart';
import 'store.dart';
import 'ui.dart';
import 'vitals.dart';

void main() async {
  await runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await Store.instance.load();
    Languages.instance.code = Store.instance.lang;
    Languages.instance.textScale = Store.instance.textScale;
    await Notifications.instance.init();
    runApp(const HealthMonitorApp());
  }, (error, stack) {
    // ignore: avoid_print
    print('STARTUP ERROR: $error\n$stack');
  });
}

class HealthMonitorApp extends StatelessWidget {
  const HealthMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Languages.instance,
      builder: (context, _) {
        final scheme = ColorScheme.fromSeed(seedColor: kPrimary);
        return MaterialApp(
          key: ValueKey(Languages.instance.code),
          title: 'My Health',
          debugShowCheckedModeBanner: false,
          builder: (context, child) => MediaQuery(
            // User-chosen text size (small / large / extra large)
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(Languages.instance.textScale)),
            child: child!,
          ),
          theme: ThemeData(
            colorScheme: scheme,
            scaffoldBackgroundColor: kBg,
            textTheme: Typography.material2021().black.apply(
              bodyColor: kText,
              displayColor: kText,
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: kPrimary,
                foregroundColor: Colors.white,
                textStyle: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 18,
                  horizontal: 24,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                foregroundColor: kText,
                textStyle: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 20,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              labelStyle: const TextStyle(fontSize: 19),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 18,
              ),
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: kCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(20)),
              ),
            ),
          ),
          home: const HomePage(),
        );
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    final now = DateTime.now();
    final greeting = t(
      now.hour < 12
          ? 'Good morning!'
          : now.hour < 18
          ? 'Good afternoon!'
          : 'Good evening!',
      now.hour < 12
          ? 'සුබ උදෑසනක්!'
          : now.hour < 18
          ? 'සුබ දහවල්!'
          : 'සුබ සැන්දෑව!',
      now.hour < 12
          ? 'காலை வணக்கம்!'
          : now.hour < 18
          ? 'மதிய வணக்கம்!'
          : 'மாலை வணக்கம்!',
    );

    // Medicine progress for today.
    final slotsNow = [
      if (now.hour < 11) 'Morning',
      if (now.hour >= 11 && now.hour < 15) 'Noon',
      if (now.hour >= 15 && now.hour < 20) 'Evening',
      if (now.hour >= 20) 'Night',
    ];
    final dueSlots = <String>{};
    var takenToday = 0;
    for (final med in store.meds) {
      for (final time in med.times) {
        if (slotsNow.contains(time) && med.takenToday[time] != true) {
          dueSlots.add(time);
        } else if (med.takenToday[time] == true) {
          takenToday++;
        }
      }
    }
    final totalSlots = store.meds.fold<int>(
      0,
      (sum, m) => sum + m.times.length,
    );

    return Scaffold(
      backgroundColor: kBg,
      body: RefreshIndicator(
        onRefresh: () async => setState(() {}),
        child: ListView(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top + 12,
            left: 20,
            right: 20,
            bottom: 40,
          ),
          children: [
            // Brand row
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: kPrimary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.health_and_safety_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'My Health',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: kPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => _pickTextSize(context),
                  icon: const Icon(Icons.format_size, size: 32),
                  color: kTextDim,
                  tooltip: t('Text size', 'අකුරු ප්‍රමාණය', 'எழுத்து அளவு'),
                ),
                IconButton(
                  onPressed: () => _pickLanguage(context),
                  icon: const Icon(Icons.language, size: 34),
                  color: kTextDim,
                  tooltip: t('Language', 'භාෂාව', 'மொழி'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              greeting,
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w700,
                color: kText,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              DateFormat('EEEE, MMMM d').format(now),
              style: const TextStyle(fontSize: 20, color: kTextDim),
            ),
            const SizedBox(height: 24),

            // Today summary
            if (store.meds.isNotEmpty) ...[
              if (dueSlots.isNotEmpty)
                _TodayAlert(count: dueSlots.length)
              else
                _TodayDone(),
              const SizedBox(height: 24),
            ],

            // Actions
            BigCard(
              icon: Icons.medication_rounded,
              title: t('My Medicines', 'මගේ ඖෂධ', 'என் மருந்துகள்'),
              subtitle: t('Take my pills', 'ඖෂධ ගන්න', 'மருந்து எடுக்க'),
              color: kPrimary,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MedsPage()),
                );
                setState(() {});
              },
            ),
            BigCard(
              icon: Icons.monitor_heart_rounded,
              title: t('My Numbers', 'මගේ අංක', 'என் எண்கள்'),
              subtitle: t(
                'Blood pressure, sugar, heart',
                'රුධිර පීඩනය, සීනි, හෘදය',
                'இரத்த அழுத்தம், சர்க்கரை, இதயம்',
              ),
              color: kInfo,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const VitalsPage()),
                );
                setState(() {});
              },
            ),
            BigCard(
              icon: Icons.event_note_rounded,
              title: t('My Appointments', 'මගේ හමුවීම්', 'என் சந்திப்புகள்'),
              subtitle: _nextAppointmentLabel(store),
              color: kAubergine,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AppointmentsPage()),
                );
                setState(() {});
              },
            ),
            BigCard(
              icon: Icons.emergency_rounded,
              title: t('Get Help', 'උදව් ලබන්න', 'உதவி பெற'),
              subtitle: t('Call for help fast', 'වේගයෙන් උදව් ලබා ගන්න', 'விரைவாக உதவி பெற'),
              color: kEmergency,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EmergencyPage()),
                );
              },
            ),
            if (totalSlots > 0) ...[
              const SizedBox(height: 8),
              Center(
                child: Text(
                  t(
                    '$takenToday of $totalSlots doses taken today',
                    'අද දින මිට කර ඇත: $takenToday/$totalSlots',
                    'இன்று எடுத்துள்ளது: $takenToday/$totalSlots',
                  ),
                  style: const TextStyle(fontSize: 16, color: kTextDim),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _pickTextSize(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(
          t('Text size', 'අකුරු ප්‍රමාණය', 'எழுத்து அளவு'),
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        ),
        children: [
          for (final (scale, label) in [
            (1.0, t('Normal', 'සාමාන්‍ය', 'சாதாரணம்')),
            (1.15, t('Large', 'ලොකු', 'பெரிது')),
            (1.3, t('Extra large', 'බොහෝ ලොකු', 'மிகப் பெரிது')),
          ])
            SimpleDialogOption(
              onPressed: () {
                Languages.instance.setTextScale(scale);
                Store.instance.textScale = scale;
                Store.instance.saveTextScale();
                Navigator.pop(ctx);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 36,
                      child: Languages.instance.textScale == scale
                          ? const Icon(
                              Icons.check_circle,
                              color: kPrimary,
                              size: 30,
                            )
                          : null,
                    ),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 25 * scale,
                        fontWeight: FontWeight.w600,
                        color: Languages.instance.textScale == scale
                            ? kPrimary
                            : kText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _nextAppointmentLabel(Store store) {
    final now = DateTime.now();
    final upcoming = store.appointments.where((a) => a.at.isAfter(now)).toList();
    if (upcoming.isEmpty) {
      return t('Doctor visits', 'වෛද්‍ය හමුවීම්', 'மருத்துவர் சந்திப்புகள்');
    }
    final next = upcoming.first;
    final when = DateFormat('EEE, MMM d - h:mm a').format(next.at);
    return t(
      'Next: ${next.doctor} • $when',
      'ඊළඟ: ${next.doctor} • $when',
      'அடுத்து: ${next.doctor} • $when',
    );
  }

  void _pickLanguage(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(
          t('Language', 'භාෂාව', 'மொழி'),
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        ),
        children: [
          for (final (code, label) in [
            ('en', 'English'),
            ('si', 'සිංහල'),
            ('ta', 'தமிழ்'),
          ])
            SimpleDialogOption(
              onPressed: () {
                Languages.instance.set(code);
                Store.instance.lang = code;
                Store.instance.saveLang();
                Navigator.pop(ctx);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 36,
                      child: Languages.instance.code == code
                          ? const Icon(
                              Icons.check_circle,
                              color: kPrimary,
                              size: 30,
                            )
                          : null,
                    ),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w600,
                        color: Languages.instance.code == code
                            ? kPrimary
                            : kText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Red-tinted card: medicines due right now.
class _TodayAlert extends StatelessWidget {
  final int count;

  const _TodayAlert({required this.count});

  @override
  Widget build(BuildContext context) {
    return ContentCard(
      borderColor: const Color(0xFFF2C6C2),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: tintOf(kEmergency),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.alarm_rounded,
              color: kEmergency,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              count == 1
                  ? t('1 medicine to take now', 'දැන් ගත යුතු ඖෂධ 1', 'இப்போது எடுக்க வேண்டிய மருந்து 1')
                  : t('$count medicines to take now', 'දැන් ගත යුතු ඖෂධ $count', 'இப்போது எடுக்க வேண்டிய மருந்துகள் $count'),
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: kEmergency,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Green-tinted card: everything taken today.
class _TodayDone extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ContentCard(
      borderColor: const Color(0xFFBFDCD5),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: tintOf(kPrimary),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              color: kPrimary,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              t('All medicines taken — well done!', 'සියලු ඖෂධ ගත්තා — සුබ පැතුම්!', 'எல்லா மருந்தும் எடுத்துவிட்டீர்கள் — வாழ்த்துகள்!'),
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: kPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
