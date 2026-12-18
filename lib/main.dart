import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import 'app_update.dart';
import 'appointments.dart';
import 'chat.dart';
import 'settings.dart';
import 'emergency.dart';
import 'l10n.dart';
import 'meds.dart';
import 'notifications.dart';
import 'setup.dart';
import 'steps.dart';
import 'store.dart';
import 'ui.dart';
import 'vitals.dart';
import 'sms.dart';
import 'widget_bridge.dart';

void main() async {
  await runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    await Store.instance.load();
    await SmsStore.instance.load();
    await AiStore.instance.load();
    SmsStore.instance.checkMissedNow();
    AppUpdate.instance.check();
    StepsStore.instance.init();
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
      animation: Listenable.merge([Languages.instance, ThemeKit.instance]),
      builder: (context, _) {
        final scheme = ColorScheme.fromSeed(seedColor: kPrimary);
        return MaterialApp(
          key: ValueKey(
            '${Languages.instance.code}-${Store.instance.fontFamily}-'
            '${ThemeKit.instance.resolvedDark}',
          ),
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
            fontFamily: fontFamilyOf(Store.instance.fontFamily),
            colorScheme: scheme,
            scaffoldBackgroundColor: kBg,
            textTheme: Typography.material2021().black.apply(
              bodyColor: kText,
              displayColor: kText,
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: kPrimary,
                foregroundColor: kOnAccent,
                textStyle: TextStyle(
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
                textStyle: TextStyle(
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
              labelStyle: TextStyle(fontSize: 19),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 18,
              ),
            ),
            dialogTheme: DialogThemeData(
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

class _HomePageState extends State<HomePage>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late final AnimationController _pop;
  late final Animation<double> _popFade;
  late final Animation<Offset> _popSlide;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Prototype's screen "pop": fade + small upward slide on tab change.
    _pop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      value: 1,
    );
    _popFade = CurvedAnimation(parent: _pop, curve: Curves.easeOut);
    _popSlide = Tween(
      begin: const Offset(0, 0.02),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _pop, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pop.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      Store.instance.checkDayRollover().then((changed) {
        if (changed && mounted) setState(() {});
      });
      SmsStore.instance.checkMissedNow();
    }
  }

  int _tab = 0; // 0 Today, 1 Medications, 2 Vitals, 3 Settings

  void _goTab(int i) {
    tapFeedback();
    setState(() => _tab = i);
    _pop.forward(from: 0);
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
      bottomNavigationBar: _BottomNav(tab: _tab, onChanged: _goTab),
      body: FadeTransition(
        opacity: _popFade,
        child: SlideTransition(
          position: _popSlide,
          child: IndexedStack(
            index: _tab,
        children: [
          RefreshIndicator(
            onRefresh: () async {
              await Store.instance.checkDayRollover();
              if (mounted) setState(() {});
            },
            child: _TodayBento(
              greeting: greeting,
              dateText: DateFormat('EEEE, MMMM d').format(now),
              taken: takenToday,
              total: totalSlots,
              dueNow: dueNowCount,
              missed: missedCount,
              nextSlot: nextLaterSlot,
              soonAppt: soonAppt,
              store: store,
              onOpenMeds: () => _goTab(1),
              onOpenVitals: () => _goTab(2),
              onOpenAppointments: _openAppointments,
              onOpenEmergency: () {
                tapFeedback();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EmergencyPage()),
                );
              },
              onShareSummary: () => _shareWeeklySummary(store),
              onChanged: () => setState(() {}),
            ),
          ),
          MedsPage(showBack: false),
          VitalsPage(showBack: false),
          SettingsPage(showBack: false),
        ],
        ),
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
          style: TextStyle(fontSize: 15, color: kTextDim),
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
                    child: Icon(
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
                          style: TextStyle(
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
                              style: TextStyle(fontSize: 17, color: kTextDim),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 30, color: kWarning),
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
                    child: Icon(
                      Icons.check_circle_rounded,
                      color: kPrimary,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(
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
                child: Icon(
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
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: kAubergine,
                      ),
                    ),
                    if (appt.place.isNotEmpty)
                      Text(
                        appt.place,
                        style: TextStyle(fontSize: 17, color: kTextDim),
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 30, color: kAubergine),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Bento "Today" screen ----------

class _TodayBento extends StatelessWidget {
  final String greeting;
  final String dateText;
  final int taken;
  final int total;
  final int dueNow;
  final int missed;
  final String? nextSlot;
  final Appointment? soonAppt;
  final Store store;
  final VoidCallback onOpenMeds;
  final VoidCallback onOpenVitals;
  final VoidCallback onOpenAppointments;
  final VoidCallback onOpenEmergency;
  final VoidCallback onShareSummary;
  final VoidCallback onChanged;

  const _TodayBento({
    required this.greeting,
    required this.dateText,
    required this.taken,
    required this.total,
    required this.dueNow,
    required this.missed,
    required this.nextSlot,
    required this.soonAppt,
    required this.store,
    required this.onOpenMeds,
    required this.onOpenVitals,
    required this.onOpenAppointments,
    required this.onOpenEmergency,
    required this.onShareSummary,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    // Which slot to show as "next": the next un-done slot, or the active one.
    final upcoming = nextSlot ?? currentDaySlot(now);
    final upcomingMeds = store.meds
        .where((m) => m.times.contains(upcoming))
        .map((m) => m.name)
        .join(', ');

    return ListView(
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 12,
        left: 16,
        right: 16,
        bottom: 24,
      ),
      children: [
        _TodayHeader(dateText: dateText, greeting: greeting),
        const SizedBox(height: 12),

        // --- Trip mode banner ---
        if (store.paused) ...[
          _TripBanner(onChanged: onChanged),
          const SizedBox(height: 12),
        ],

        // --- Update-available banner ---
        _UpdateBanner(),
        const SizedBox(height: 12),

        // --- Next-dose hero ---
        if (total > 0) ...[
          _NextDoseHero(
            taken: taken,
            total: total,
            upcoming: upcoming,
            medNames: upcomingMeds,
            onTap: onOpenMeds,
          ),
          const SizedBox(height: 12),
          if (dueNow > 0 || missed > 0)
            _TodayAlert(
              dueNow: dueNow,
              missed: missed,
              taken: taken,
              total: total,
              onTap: onOpenMeds,
            )
          else
            _TodayDone(
              allDone: taken == total,
              nextSlot: nextSlot,
              taken: taken,
              total: total,
              onTap: onOpenMeds,
            ),
          const SizedBox(height: 12),
        ],

        // --- Quick vitals + supply grid ---
        if (store.meds.isNotEmpty || store.vitals.isNotEmpty) ...[
          _QuickVitals(
            store: store,
            onTap: onOpenVitals,
            onOpenMeds: onOpenMeds,
          ),
          const SizedBox(height: 12),
        ],

        // --- Soon appointment banner ---
        if (soonAppt != null) ...[
          _SoonAppointmentBanner(appt: soonAppt!, onTap: onOpenAppointments),
          const SizedBox(height: 12),
        ],

        // --- Appointment strip ---
        _AppointmentStrip(
          label: nextAppointmentLabel(store),
          onTap: onOpenAppointments,
        ),
        const SizedBox(height: 14),

        // --- SOS ---
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onOpenEmergency,
            style: FilledButton.styleFrom(
              backgroundColor: kEmergency,
              foregroundColor: kOnAccent,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            icon: Icon(Icons.phone_rounded, size: 28),
            label: Text(
              t('Call for help', 'හදිසි උදව්', 'அவசர உதவி'),
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        if (total > 0 || store.vitals.isNotEmpty) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onShareSummary,
              icon: Icon(Icons.ios_share, size: 26, color: kInfo),
              label: Text(
                t(
                  'Send weekly summary to family',
                  'සතිපතා සාරාංශය පවුලට යවන්න',
                  'வாராந்திர சுருக்கத்தை குடும்பத்திற்கு அனுப்பு',
                ),
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: kInfo,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: kInfo, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// Header card with greeting + dark-mode toggle.
class _TodayHeader extends StatelessWidget {
  final String greeting;
  final String dateText;

  const _TodayHeader({required this.greeting, required this.dateText});

  @override
  Widget build(BuildContext context) {
    return ContentCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: tintOf(kPrimary),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.eco_rounded, color: kPrimary, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dateText, style: TextStyle(fontSize: 14, color: kTextDim)),
                Text(
                  greeting,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: kText,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton.outlined(
            onPressed: () {
              tapFeedback();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChatPage()),
              );
            },
            tooltip: t('Health assistant', 'සෞඛ්‍ය සහායක', 'சுகாதார உதவியாளர்'),
            style: IconButton.styleFrom(
              backgroundColor: tintOf(kInfo),
              foregroundColor: kInfo,
              side: BorderSide.none,
            ),
            icon: Icon(Icons.chat_bubble_rounded, size: 24),
          ),
          const SizedBox(width: 8),
          IconButton.outlined(
            onPressed: () {
              tapFeedback();
              ThemeKit.instance.toggle();
              Store.instance.saveThemeMode();
            },
            tooltip: t('Dark mode', 'අඳුරු පෙනුම', 'இருள் பார்வை'),
            style: IconButton.styleFrom(
              backgroundColor: tintOf(kPrimary),
              foregroundColor: kPrimary,
              side: BorderSide.none,
            ),
            icon: Icon(
              ThemeKit.instance.resolvedDark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              size: 26,
            ),
          ),
        ],
      ),
    );
  }
}

// Amber trip-mode banner.
class _TripBanner extends StatelessWidget {
  final VoidCallback onChanged;

  const _TripBanner({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return ContentCard(
      backgroundColor: tintOf(kWarning),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(Icons.flight_takeoff_rounded, color: kWarning, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              t(
                'Trip mode is on — reminders are paused.',
                'සංචාර මාදිලිය ක්‍රියාත්මකයි — සිහිත්තම් නවතා ඇත.',
                'பயண முறை இயக்கத்தில் உள்ளது — நினைவூட்டல்கள் நிறுத்தப்பட்டன.',
              ),
              style: TextStyle(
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
              Store.instance.paused = false;
              await Store.instance.savePaused();
              await Notifications.instance.rescheduleAll();
              await Notifications.instance.rescheduleAppointmentReminders();
              await WidgetBridge.pushNextDose();
              onChanged();
            },
            child: Text(
              t('Turn off', 'අක්‍රීය කරන්න', 'முடக்கு'),
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

// Next-dose hero card with progress ring.
class _NextDoseHero extends StatelessWidget {
  final int taken;
  final int total;
  final String upcoming;
  final String medNames;
  final VoidCallback onTap;

  const _NextDoseHero({
    required this.taken,
    required this.total,
    required this.upcoming,
    required this.medNames,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ContentCard(
      padding: const EdgeInsets.all(18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Decorative soft circle, overflowing top-right (prototype touch).
            Positioned(
              right: -40,
              top: -40,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: kAccentSoft,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            InkWell(onTap: onTap, child: _heroRow()),
          ],
        ),
      ),
    );
  }

  Widget _heroRow() {
    return Row(
      children: [
        SizedBox(
          width: 86,
          height: 86,
          child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 86,
                    height: 86,
                    child: CircularProgressIndicator(
                      value: taken / total,
                      strokeWidth: 9,
                      strokeCap: StrokeCap.round,
                      color: kPrimary,
                      backgroundColor: kBorder,
                    ),
                  ),
                  Text(
                    '$taken/$total',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: kText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: tintOf(kPrimary),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      t('NEXT DOSE', 'ඊළඟ මාත්‍රාව', 'அடுத்த டோஸ்'),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: kPrimary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${slotLabel(upcoming)} · ${slotTimeHint(upcoming)}',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: kText,
                    ),
                  ),
                  if (medNames.isNotEmpty)
                    Text(
                      medNames,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 17, color: kTextDim),
                    ),
                ],
              ),
            ),
          ],
        );
  }
}

// Latest vitals + supply as a 2x2 bento grid with status dots.
class _QuickVitals extends StatelessWidget {
  final Store store;
  final VoidCallback onTap;
  final VoidCallback onOpenMeds;

  const _QuickVitals({
    required this.store,
    required this.onTap,
    required this.onOpenMeds,
  });

  @override
  Widget build(BuildContext context) {
    Widget tile({
      required IconData icon,
      required String label,
      required String value,
      String? unit,
      required String status,
      required Color statusColor,
      required VoidCallback press,
    }) {
      return ContentCard(
        padding: const EdgeInsets.all(14),
        child: InkWell(
          onTap: press,
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 19, color: kTextDim),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: kTextDim,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: value,
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: kText,
                      ),
                    ),
                    if (unit != null)
                      TextSpan(
                        text: ' $unit',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: kTextDim,
                        ),
                      ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      status,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    (String, Color, String) vitalStatus(String type) {
      final v = store.vitals.where((x) => x.type == type).firstOrNull;
      if (v == null) {
        return (
          t('Tap to add', 'එක්කරන්න', 'சேர்க்கவும்'),
          kTextDim,
          '—',
        );
      }
      final a = assessVital(v);
      return (a.label, a.color, type == 'bp' ? '${v.value1}/${v.value2}' : '${v.value1}');
    }

    final heart = vitalStatus('pulse');
    final bp = vitalStatus('bp');
    final sugar = vitalStatus('sugar');
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: tile(
                icon: Icons.favorite_outline_rounded,
                label: t('HEART', 'හෘදය', 'இதயம்'),
                value: heart.$3,
                unit: heart.$3 == '—' ? null : 'bpm',
                status: heart.$1,
                statusColor: heart.$2,
                press: onTap,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: tile(
                icon: Icons.water_drop_outlined,
                label: t('BLOOD PRESSURE', 'රුධිර පීඩනය', 'இரத்த அழுத்தம்'),
                value: bp.$3,
                status: bp.$1,
                statusColor: bp.$2,
                press: onTap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: tile(
                icon: Icons.science_outlined,
                label: t('SUGAR', 'සීනි', 'சர்க்கரை'),
                value: sugar.$3,
                status: sugar.$1,
                statusColor: sugar.$2,
                press: onTap,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AnimatedBuilder(
                animation: StepsStore.instance,
                builder: (context, _) {
                  final steps = StepsStore.instance.today;
                  final pct = (steps * 100 / StepsStore.goal).round();
                  return tile(
                    icon: Icons.show_chart_rounded,
                    label: t('STEPS', 'පියවර', 'படிகள்'),
                    value: NumberFormat('#,###').format(steps),
                    status: t(
                      '$pct% of goal',
                      'ඉලක්කයෙන් $pct%',
                      'இலக்கில் $pct%',
                      '$pct% daripada sasaran',
                    ),
                    statusColor: pct >= 100 ? kPrimary : kTextDim,
                    press: onTap,
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// Appointment strip with date tile.
class _AppointmentStrip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _AppointmentStrip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final nextAppt = Store.instance.appointments
        .where((a) => a.at.isAfter(now))
        .firstOrNull;
    return ContentCard(
      padding: const EdgeInsets.all(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: tintOf(kEmergency),
                borderRadius: BorderRadius.circular(14),
              ),
              child: nextAppt == null
                  ? Icon(Icons.event_note_rounded, color: kEmergency, size: 26)
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('MMM').format(nextAppt.at).toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: kEmergency,
                          ),
                        ),
                        Text(
                          '${nextAppt.at.day}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: kEmergency,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('My Appointments', 'මගේ හමුවීම්', 'என் சந்திப்புகள்'),
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: kText,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16, color: kTextDim),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: kTextDim, size: 30),
          ],
        ),
      ),
    );
  }
}

// Bottom navigation: four labeled tabs, 56px+ targets.
class _BottomNav extends StatelessWidget {
  final int tab;
  final ValueChanged<int> onChanged;

  const _BottomNav({required this.tab, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.home_rounded, t('Today', 'අද', 'இன்று')),
      (Icons.medication_rounded, t('Medications', 'ඖෂධ', 'மருந்துகள்')),
      (Icons.monitor_heart_rounded, t('Vitals', 'වාර්තා', 'பரிசோதனைகள்')),
      (Icons.settings_rounded, t('Settings', 'සැකසුම්', 'அமைப்புகள்')),
    ];
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: kCardSoft,
          border: Border(top: BorderSide(color: kBorder)),
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: TextButton(
                  onPressed: () => onChanged(i),
                  style: TextButton.styleFrom(
                    foregroundColor: tab == i ? kPrimary : kTextDim,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: const RoundedRectangleBorder(),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(items[i].$1, size: 26),
                      const SizedBox(height: 2),
                      Text(
                        items[i].$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: tab == i ? kPrimary : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

  String nextAppointmentLabel(Store store) {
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



// --- Update-available banner (appears on Today when a new release exists) ---
class _UpdateBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppUpdate.instance,
      builder: (context, _) {
        if (!AppUpdate.instance.updateAvailable) return const SizedBox.shrink();
        return ContentCard(
          borderColor: kWarning,
          child: InkWell(
            onTap: () {
              tapFeedback();
              AppUpdate.instance.openDownload();
            },
            borderRadius: BorderRadius.circular(16),
            child: Row(
              children: [
                Icon(Icons.system_update_rounded, color: kWarning, size: 34),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t(
                          'New version ${AppUpdate.instance.latestVersion} is ready',
                          'නව අනුවාදය ${AppUpdate.instance.latestVersion} සූදානම්',
                          'புதிய பதிப்பு ${AppUpdate.instance.latestVersion} தயார்',
                        ),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: kText,
                        ),
                      ),
                      Text(
                        t(
                          'Tap to download the update.',
                          'යාවත්කාලීනය බාගැනීමට තට්ටු කරන්න.',
                          'பதிவிறக்க தட்டவும்.',
                          'Ketik untuk muat turun kemas kini.',
                        ),
                        style: TextStyle(fontSize: 15, color: kTextDim),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: kTextDim, size: 30),
              ],
            ),
          ),
        );
      },
    );
  }
}
