import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import 'appointments.dart';
import 'settings.dart';
import 'emergency.dart';
import 'l10n.dart';
import 'meds.dart';
import 'notifications.dart';
import 'setup.dart';
import 'store.dart';
import 'ui.dart';
import 'vitals.dart';
import 'widget_bridge.dart';

void main() async {
  await runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await Store.instance.load();
    Languages.instance.code = Store.instance.lang;
    Languages.instance.textScale = Store.instance.textScale;
    Store.instance.onMedsChanged = WidgetBridge.pushNextDose;
    await WidgetBridge.pushNextDose();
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
          home: const _RootGate(),
        );
      },
    );
  }
}

class _RootGate extends StatefulWidget {
  const _RootGate();

  @override
  State<_RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<_RootGate> {
  @override
  Widget build(BuildContext context) {
    if (!Store.instance.setupDone) {
      return SetupPage(onFinished: () => setState(() {}));
    }
    return const HomePage();
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      Store.instance.checkDayRollover().then((changed) {
        if (changed && mounted) setState(() {});
      });
    }
  }

  Future<void> _openMeds() async {
    tapFeedback();
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MedsPage()),
    );
    setState(() {});
  }

  Future<void> _openAppointments() async {
    tapFeedback();
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AppointmentsPage()),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    final now = DateTime.now();
    final baseGreeting = t(
      now.hour < 12
          ? 'Good morning'
          : now.hour < 18
          ? 'Good afternoon'
          : 'Good evening',
      now.hour < 12
          ? 'සුබ උදෑසනක්'
          : now.hour < 18
          ? 'සුබ දහවල්'
          : 'සුබ සැන්දෑව',
      now.hour < 12
          ? 'காலை வணக்கம்'
          : now.hour < 18
          ? 'மதிய வணக்கம்'
          : 'மாலை வணக்கம்',
    );
    final name = store.userName.trim();
    final greeting = name.isEmpty ? '$baseGreeting!' : '$baseGreeting, $name!';

    // Medicine progress for today.
    final activeSlot = currentDaySlot(now);
    final activeIdx = daySlots.indexOf(activeSlot);
    var dueNowCount = 0;
    var missedCount = 0;
    var takenToday = 0;
    String? nextLaterSlot;
    for (final med in store.meds) {
      for (final time in med.times) {
        final taken = med.takenToday[time] == true;
        if (taken) {
          takenToday++;
          continue;
        }
        final idx = daySlots.indexOf(time);
        if (time == activeSlot) {
          dueNowCount++;
        } else if (idx != -1 && idx < activeIdx) {
          missedCount++;
        } else if (idx > activeIdx) {
          if (nextLaterSlot == null || idx < daySlots.indexOf(nextLaterSlot)) {
            nextLaterSlot = time;
          }
        }
      }
    }
    final totalSlots = store.meds.fold<int>(
      0,
      (sum, m) => sum + m.times.length,
    );

    // Check if there's an appointment today or tomorrow.
    final soonAppt = store.appointments.where((a) {
      final diff = a.at.difference(now);
      return diff.inMinutes >= -60 && diff.inHours < 48;
    }).firstOrNull;

    return Scaffold(
      backgroundColor: kBg,
      body: RefreshIndicator(
        onRefresh: () async {
          await Store.instance.checkDayRollover();
          if (mounted) setState(() {});
        },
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
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: kPrimary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.health_and_safety_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'My Health',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: kPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                _HeaderPillButton(
                  icon: Icons.settings_rounded,
                  tooltip: t('Settings', 'සැකසුම්', 'அமைப்புகள்'),
                  onTap: () async {
                    tapFeedback();
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsPage()),
                    );
                    setState(() {});
                  },
                ),
                const SizedBox(width: 8),
                _HeaderPillButton(
                  icon: Icons.format_size,
                  tooltip: t('Text size', 'අකුරු ප්‍රමාණය', 'எழுத்து அளவு'),
                  onTap: () => _pickTextSize(context),
                ),
                const SizedBox(width: 8),
                _HeaderPillButton(
                  icon: Icons.language,
                  tooltip: t('Language', 'භාෂාව', 'மொழி'),
                  onTap: () => _pickLanguage(context),
                ),
              ],
            ),
            const SizedBox(height: 22),
            if (Store.instance.paused) ...[
              ContentCard(
                backgroundColor: tintOf(kWarning),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.flight_takeoff_rounded,
                      color: kWarning,
                      size: 30,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        t(
                          'Trip mode is on — reminders are paused.',
                          'සංචාර මාදිලිය ක්‍රියාත්මකයි — සිහිත්තම් නවතා ඇත.',
                          'பயண முறை இயக்கத்தில் உள்ளது — நினைவூட்டல்கள் நிறுத்தப்பட்டன.',
                        ),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: kText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () async {
                        tapFeedback();
                        setState(() => Store.instance.paused = false);
                        await Store.instance.savePaused();
                        await Notifications.instance.rescheduleAll();
                        await Notifications.instance
                            .rescheduleAppointmentReminders();
                        await WidgetBridge.pushNextDose();
                        if (mounted) setState(() {});
                      },
                      child: Text(
                        t('Turn off', 'අක්‍රීය කරන්න', 'முடக்கு'),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              greeting,
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w700,
                color: kText,
                letterSpacing: -0.5,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              DateFormat('EEEE, MMMM d').format(now),
              style: const TextStyle(fontSize: 20, color: kTextDim),
            ),
            const SizedBox(height: 22),

            // Today summary
            if (totalSlots > 0) ...[
              if (dueNowCount > 0 || missedCount > 0)
                _TodayAlert(
                  dueNow: dueNowCount,
                  missed: missedCount,
                  taken: takenToday,
                  total: totalSlots,
                  onTap: _openMeds,
                )
              else
                _TodayDone(
                  allDone: takenToday == totalSlots,
                  nextSlot: nextLaterSlot,
                  taken: takenToday,
                  total: totalSlots,
                  onTap: _openMeds,
                ),
              const SizedBox(height: 14),
            ],
            if (soonAppt != null) ...[
              _SoonAppointmentBanner(
                appt: soonAppt,
                onTap: _openAppointments,
              ),
              const SizedBox(height: 14),
            ],
            if (totalSlots > 0 || soonAppt != null) const SizedBox(height: 6),

            // Actions
            BigCard(
              icon: Icons.medication_rounded,
              title: t('My Medicines', 'මගේ ඖෂධ', 'என் மருந்துகள்'),
              subtitle: t('Take my pills', 'ඖෂධ ගන්න', 'மருந்து எடுக்க'),
              color: kPrimary,
              onTap: _openMeds,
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
                tapFeedback();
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
              onTap: _openAppointments,
            ),
            BigCard(
              icon: Icons.emergency_rounded,
              title: t('Get Help', 'උදව් ලබන්න', 'உதவி பெற'),
              subtitle: t('Call for help fast', 'වේගයෙන් උදව් ලබා ගන්න', 'விரைவாக உதவி பெற'),
              color: kEmergency,
              backgroundColor: const Color(0xFFFFF8F7),
              borderColor: const Color(0xFFF0C0BD),
              onTap: () {
                tapFeedback();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EmergencyPage()),
                );
              },
            ),
            if (totalSlots > 0 || store.vitals.isNotEmpty) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _shareWeeklySummary(store),
                  icon: const Icon(Icons.ios_share, size: 26, color: kInfo),
                  label: Text(
                    t(
                      'Send weekly summary to family',
                      'සතිපතා සාරාංශය පවුලට යවන්න',
                      'வாராந்திர சுருக்கத்தை குடும்பத்திற்கு அனுப்பு',
                    ),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: kInfo,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: kInfo, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _shareWeeklySummary(Store store) {
    tapFeedback();
    final now = DateTime.now();
    final lines = <String>[];

    final who = store.userName.trim();
    lines.add(
      t(
        who.isEmpty
            ? 'Weekly health summary'
            : "$who's weekly health summary",
        who.isEmpty
            ? 'සතිපතා සෞඛ්‍ය සාරාංශය'
            : '$who ගේ සතිපතා සෞඛ්‍ය සාරාංශය',
        who.isEmpty
            ? 'வாராந்திர சுகாதார சுருக்கம்'
            : '$who இன் வாராந்திர சுகாதார சுருக்கம்',
        who.isEmpty
            ? 'Ringkasan kesihatan mingguan'
            : 'Ringkasan kesihatan mingguan $who',
      ),
    );

    // Adherence: history (6 days before today) + today's live counts.
    final activeSlot = currentDaySlot(now);
    final activeIdx = daySlots.indexOf(activeSlot);
    var todayTaken = 0;
    var todayTotal = 0;
    final missedToday = <String>[];
    for (final med in store.meds) {
      for (final time in med.times) {
        todayTotal++;
        final idx = daySlots.indexOf(time);
        if (med.takenToday[time] == true) {
          todayTaken++;
        } else if (idx <= activeIdx) {
          missedToday.add('${med.name} (${slotLabel(time)})');
        }
      }
    }
    var weekTaken = todayTaken;
    var weekTotal = todayTotal;
    for (var d = 1; d <= 6; d++) {
      final key = dateKey(now.subtract(Duration(days: d)));
      final rec = store.history[key];
      if (rec != null) {
        weekTaken += rec['taken'] ?? 0;
        weekTotal += rec['total'] ?? 0;
      }
    }
    if (weekTotal > 0) {
      final pct = ((weekTaken / weekTotal) * 100).round();
      lines.add('');
      lines.add(
        t(
          'Medicines: $weekTaken of $weekTotal doses ($pct%)',
          'Ubat: $weekTaken daripada $weekTotal dos ($pct%)',
          'ඖෂධ: $weekTotal න් $weekTaken මාත්‍රා ($pct%)',
          'மருந்துகள்: $weekTotal இல் $weekTaken மாத்திரைகள் ($pct%)',
        ),
      );
    }
    if (missedToday.isNotEmpty) {
      lines.add(
        t(
          'Missed today: ${missedToday.join(', ')}',
          'Tertinggal hari ini: ${missedToday.join(', ')}',
          'අද මඟහැරිණි: ${missedToday.join(', ')}',
          'இன்று தவறவிட்டது: ${missedToday.join(', ')}',
        ),
      );
    }

    // Latest readings.
    for (final type in ['bp', 'sugar', 'pulse']) {
      final latest = store.vitals.where((v) => v.type == type).toList();
      if (latest.isEmpty) continue;
      final v = latest.first;
      final when = formatWhen(v.at);
      final label = switch (type) {
        'bp' => t('Blood pressure', 'රුධිර පීඩනය', 'இரத்த அழுத்தம்'),
        'sugar' => t('Blood sugar', 'රුධිර සීනි', 'இரத்த சர்க்கரை'),
        _ => t('Heart rate', 'හෘද වේගය', 'இதயத் துடிப்பு'),
      };
      final value = type == 'bp' ? '${v.value1}/${v.value2}' : '${v.value1}';
      lines.add('$label: $value ($when)');
    }

    // Next appointment.
    final nextAppt = store.appointments
        .where((a) => a.at.isAfter(now))
        .firstOrNull;
    if (nextAppt != null) {
      final when = DateFormat('EEE, MMM d, h:mm a').format(nextAppt.at);
      lines.add(
        t(
          'Next appointment: ${nextAppt.doctor} - $when',
          'Temu janji seterusnya: ${nextAppt.doctor} - $when',
          'ඊළඟ හමුවීම: ${nextAppt.doctor} - $when',
          'அடுத்த சந்திப்பு: ${nextAppt.doctor} - $when',
        ),
      );
    }

    SharePlus.instance.share(ShareParams(text: lines.join('\n')));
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
            ('ms', 'Bahasa Melayu'),
            ('si', 'සිංහල'),
            ('ta', 'தமிழ்'),
          ])
            SimpleDialogOption(
              onPressed: () {
                Languages.instance.set(code);
                Store.instance.lang = code;
                Store.instance.saveLang();
                Notifications.instance.rescheduleAll();
                Notifications.instance.rescheduleAppointmentReminders();
                WidgetBridge.pushNextDose();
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

class _HeaderPillButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderPillButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: kCard,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: kBorder, width: 1.2),
            ),
            child: Icon(icon, size: 26, color: kText),
          ),
        ),
      ),
    );
  }
}

class _DoseProgressBar extends StatelessWidget {
  final int taken;
  final int total;
  final Color color;

  const _DoseProgressBar({
    required this.taken,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : (taken / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: tintOf(color),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          t(
            '$taken of $total doses taken today',
            'අද දින ගෙන ඇත: $taken/$total',
            'இன்று எடுத்துள்ளது: $taken/$total',
          ),
          style: const TextStyle(fontSize: 15, color: kTextDim),
        ),
      ],
    );
  }
}

/// Warm amber-tinted card: medicines due now or missed earlier today.
class _TodayAlert extends StatelessWidget {
  final int dueNow;
  final int missed;
  final int taken;
  final int total;
  final VoidCallback onTap;

  const _TodayAlert({
    required this.dueNow,
    required this.missed,
    required this.taken,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final String headline;
    if (dueNow > 0) {
      headline = dueNow == 1
          ? t('1 medicine to take now', 'දැන් ගත යුතු ඖෂධ 1', 'இப்போது எடுக்க வேண்டிய மருந்து 1')
          : t('$dueNow medicines to take now', 'දැන් ගත යුතු ඖෂධ $dueNow', 'இப்போது எடுக்க வேண்டிய மருந்துகள் $dueNow');
    } else {
      headline = missed == 1
          ? t('1 earlier dose not checked off', 'කලින් මඟහැරුණු මාත්‍රාව 1', 'முந்தைய 1 மருந்து குறிக்கப்படவில்லை')
          : t('$missed earlier doses not checked off', 'කලින් මඟහැරුණු මාත්‍රා $missed', 'முந்தைய $missed மருந்துகள் குறிக்கப்படவில்லை');
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: ContentCard(
          borderColor: const Color(0xFFF3D19E),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: tintOf(kWarning),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.alarm_rounded,
                      color: kWarning,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          headline,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            color: kWarning,
                          ),
                        ),
                        if (dueNow > 0 && missed > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              t(
                                '+ $missed from earlier today',
                                '+ අද කලින් මඟහැරුණු $missed',
                                '+ இன்று முந்தையது $missed',
                              ),
                              style: const TextStyle(fontSize: 17, color: kTextDim),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 30, color: kWarning),
                ],
              ),
              _DoseProgressBar(taken: taken, total: total, color: kWarning),
            ],
          ),
        ),
      ),
    );
  }
}

/// Green-tinted card: all due doses taken (or everything for the day).
class _TodayDone extends StatelessWidget {
  final bool allDone;
  final String? nextSlot;
  final int taken;
  final int total;
  final VoidCallback onTap;

  const _TodayDone({
    required this.allDone,
    required this.nextSlot,
    required this.taken,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = allDone
        ? t(
            'All medicines taken — well done!',
            'සියලු ඖෂධ ගත්තා — සුබ පැතුම්!',
            'எல்லா மருந்தும் எடுத்துவிட்டீர்கள் — வாழ்த்துகள்!',
          )
        : nextSlot != null
        ? t(
            'On track — next dose: ${slotLabel(nextSlot!)}',
            'හොඳයි — ඊළඟ වේලාව: ${slotLabel(nextSlot!)}',
            'நல்லது — அடுத்த நேரம்: ${slotLabel(nextSlot!)}',
          )
        : t(
            'All medicines taken — well done!',
            'සියලු ඖෂධ ගත්තා — සුබ පැතුම්!',
            'எல்லா மருந்தும் எடுத்துவிட்டீர்கள் — வாழ்த்துகள்!',
          );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: ContentCard(
          borderColor: const Color(0xFFBFDCD5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
                      text,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: kPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              _DoseProgressBar(taken: taken, total: total, color: kPrimary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Plum-tinted banner when an appointment is today or tomorrow.
class _SoonAppointmentBanner extends StatelessWidget {
  final Appointment appt;
  final VoidCallback onTap;

  const _SoonAppointmentBanner({required this.appt, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isToday =
        appt.at.year == now.year &&
        appt.at.month == now.month &&
        appt.at.day == now.day;
    final dayWord = isToday
        ? t('Today', 'අද', 'இன்று')
        : t('Tomorrow', 'හෙට', 'நாளை');
    final time = DateFormat('h:mm a').format(appt.at);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: ContentCard(
          borderColor: const Color(0xFFD9CBDF),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: tintOf(kAubergine),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.event_available_rounded,
                  color: kAubergine,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$dayWord $time • ${appt.doctor}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: kAubergine,
                      ),
                    ),
                    if (appt.place.isNotEmpty)
                      Text(
                        appt.place,
                        style: const TextStyle(fontSize: 17, color: kTextDim),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 30, color: kAubergine),
            ],
          ),
        ),
      ),
    );
  }
}
