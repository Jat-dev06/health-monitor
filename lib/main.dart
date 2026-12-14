import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'emergency.dart';
import 'l10n.dart';
import 'meds.dart';
import 'notifications.dart';
import 'store.dart';
import 'ui.dart';
import 'vitals.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.instance.load();
  Languages.instance.code = Store.instance.lang;
  await Notifications.instance.init();
  runApp(const HealthMonitorApp());
}

class HealthMonitorApp extends StatelessWidget {
  const HealthMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Languages.instance,
      builder: (context, _) => MaterialApp(
        key: ValueKey(Languages.instance.code),
        title: 'My Health',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: kGreen),
          scaffoldBackgroundColor: kBg,
          // Comfortable reading size for everyone; layouts already use large text.
          textTheme: Typography.material2021().black.apply(
            bodyColor: const Color(0xFF222222),
          ),
        ),
        home: const HomePage(),
      ),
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

    final slotsNow = [
      if (now.hour < 11) 'Morning',
      if (now.hour >= 11 && now.hour < 15) 'Noon',
      if (now.hour >= 15 && now.hour < 20) 'Evening',
      if (now.hour >= 20) 'Night',
    ];
    final dueCount = store.meds
        .where((m) => m.times.any((t) => slotsNow.contains(t) && m.takenToday[t] != true))
        .length;

    return Scaffold(
      backgroundColor: kBg,
      body: RefreshIndicator(
        onRefresh: () async => setState(() {}),
        child: ListView(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top + 24,
            left: 20,
            right: 20,
            bottom: 40,
          ),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        greeting,
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF222222),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        DateFormat('EEEE, MMMM d').format(now),
                        style: const TextStyle(
                          fontSize: 22,
                          color: Color(0xFF666666),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _pickLanguage(context),
                  icon: const Icon(Icons.language, size: 36),
                  color: const Color(0xFF666666),
                  tooltip: t('Language', 'භාෂාව', 'மொழி'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (dueCount > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Text(
                  dueCount == 1
                      ? t('1 medicine to take now', 'දැන් ගත යුතු ඖෂධ 1', 'இப்போது எடுக்க வேண்டிய மருந்து 1')
                      : t('$dueCount medicines to take now', 'දැන් ගත යුතු ඖෂධ $dueCount', 'இப்போது எடுக்க வேண்டிய மருந்துகள் $dueCount'),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: kRed,
                  ),
                ),
              ),
            BigCard(
              icon: Icons.medication_rounded,
              title: t('My Medicines', 'මගේ ඖෂධ', 'என் மருந்துகள்'),
              subtitle: t('Take my pills', 'ඖෂධ ගන්න', 'மருந்து எடுக்க'),
              color: kGreen,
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
              color: kBlue,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const VitalsPage()),
                );
                setState(() {});
              },
            ),
            BigCard(
              icon: Icons.emergency_rounded,
              title: t('Get Help', 'උදව් ලබන්න', 'உதவி பெற'),
              subtitle: t('Call for help fast', 'වේගයෙන් උදව් ලබා ගන්න', 'விரைவாக உதவி பெற'),
              color: kRed,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EmergencyPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _pickLanguage(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(
          t('Language', 'භාෂාව', 'மொழி'),
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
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
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Languages.instance.code == code
                        ? kGreen
                        : const Color(0xFF222222),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
