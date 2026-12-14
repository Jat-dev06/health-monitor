import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'emergency.dart';
import 'meds.dart';
import 'store.dart';
import 'ui.dart';
import 'vitals.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Store.instance.load();
  runApp(const HealthMonitorApp());
}

class HealthMonitorApp extends StatelessWidget {
  const HealthMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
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
    final greeting = now.hour < 12
        ? 'Good morning!'
        : now.hour < 18
        ? 'Good afternoon!'
        : 'Good evening!';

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
              style: const TextStyle(fontSize: 22, color: Color(0xFF666666)),
            ),
            const SizedBox(height: 28),
            if (dueCount > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Text(
                  '$dueCount medicine${dueCount == 1 ? '' : 's'} to take now',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: kRed,
                  ),
                ),
              ),
            BigCard(
              icon: Icons.medication_rounded,
              title: 'My Medicines',
              subtitle: 'Take my pills',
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
              title: 'My Numbers',
              subtitle: 'Blood pressure, sugar, heart',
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
              title: 'Get Help',
              subtitle: 'Call for help fast',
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
}
