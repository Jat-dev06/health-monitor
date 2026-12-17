import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_monitor/appointments.dart';
import 'package:health_monitor/emergency.dart';
import 'package:health_monitor/l10n.dart';
import 'package:health_monitor/main.dart';
import 'package:health_monitor/meds.dart';
import 'package:health_monitor/store.dart';
import 'package:health_monitor/ui.dart';
import 'package:health_monitor/backup.dart';
import 'package:health_monitor/vitals.dart';
import 'package:health_monitor/week.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final store = Store.instance;
    store.meds = [];
    store.vitals = [];
    store.appointments = [];
    store.userName = '';
    store.emergencyName = '';
    store.emergencyPhone = '';
    store.emergencyServiceNumber = '911';
    store.bloodType = '';
    store.allergies = '';
    store.conditions = '';
    store.lang = 'en';
    store.textScale = 1.0;
    store.setupDone = true;
    Languages.instance.code = 'en';
    Languages.instance.textScale = 1.0;
  });

  testWidgets('home shows bento today, bottom tabs, and switches tabs', (tester) async {
    await tester.pumpWidget(const HealthMonitorApp());
    await tester.pumpAndSettle();
    // Bento pieces
    expect(find.text('Call for help'), findsOneWidget);
    expect(find.text('My Appointments'), findsOneWidget);
    // Bottom nav tabs
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Medications'), findsOneWidget);
    expect(find.text('Vitals'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    // Switch to the medications tab
    await tester.tap(find.text('Medications'));
    await tester.pumpAndSettle();
    expect(find.text('My Medicines'), findsOneWidget);
  });

  testWidgets('dark mode toggle flips the palette', (tester) async {
    await tester.pumpWidget(const HealthMonitorApp());
    await tester.pumpAndSettle();
    final before = kBg;
    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();
    expect(ThemeKit.instance.resolvedDark, true);
    expect(kBg, isNot(before));
    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);
  });

  testWidgets('blood pressure recorder changes value with + and saves', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: VitalsRecorderPage(type: 'bp')),
    );
    await tester.pumpAndSettle();

    expect(find.text('120'), findsOneWidget);
    expect(find.text('80'), findsOneWidget);
    expect(find.text('Normal'), findsOneWidget);

    // Tap + on the top number 4 times: 120 + 4*5 = 140
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pump();
    expect(find.text('140'), findsOneWidget);
    expect(find.text('High — check with doctor'), findsOneWidget);

    // Tap + on the bottom number: 80 + 5 = 85
    await tester.tap(find.byIcon(Icons.add).last);
    await tester.pump();
    expect(find.text('85'), findsOneWidget);

    await tester.tap(find.text('Save this reading'));
    await tester.pumpAndSettle();

    expect(Store.instance.vitals.length, 1);
    expect(Store.instance.vitals.first.type, 'bp');
    expect(Store.instance.vitals.first.value1, 140);
    expect(Store.instance.vitals.first.value2, 85);
  });

  testWidgets('medication can be marked taken and resets are isolated', (
    tester,
  ) async {
    final med = Medication(
      name: 'Aspirin',
      dosage: '1 pill',
      times: ['Morning', 'Night'],
    );
    Store.instance.meds.add(med);
    await tester.pumpWidget(const HealthMonitorApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Medications'));
    await tester.pumpAndSettle();

    expect(find.text('Aspirin'), findsOneWidget);
    expect(med.takenToday['Morning'], isNot(true));

    await tester.tap(find.widgetWithText(OutlinedButton, 'Morning'));
    await tester.pump();
    expect(med.takenToday['Morning'], true);
    expect(med.takenToday['Night'], isNot(true));
  });

  testWidgets('adding first medicine from empty state updates screen immediately', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: MedsPage()));
    await tester.pumpAndSettle();

    expect(find.text('No medicines yet'), findsOneWidget);

    await tester.tap(find.text('Add a medicine'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Medicine name'),
      'Metformin',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'How much? (e.g. 1 pill)'),
      '1 tablet',
    );
    await tester.tap(find.text('After food'));
    await tester.tap(find.textContaining('Morning'));
    await tester.pump();

    await tester.ensureVisible(find.text('Save medicine'));
    await tester.tap(find.text('Save medicine'));
    await tester.pumpAndSettle();

    expect(find.text('No medicines yet'), findsNothing);
    expect(find.text('Metformin'), findsOneWidget);
    expect(find.text('After food'), findsOneWidget);
  });

  testWidgets('medicine can be edited and deleted with confirmation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Store.instance.meds.add(
      Medication(name: 'Aspirin', dosage: '1 pill', times: ['Morning']),
    );
    await tester.pumpWidget(const MaterialApp(home: MedsPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Medicine name'),
      'Aspirin Low Dose',
    );
    await tester.ensureVisible(find.text('Save medicine'));
    await tester.tap(find.text('Save medicine'));
    await tester.pumpAndSettle();

    expect(find.text('Aspirin Low Dose'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Delete medicine'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete medicine'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Aspirin Low Dose?'), findsOneWidget);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(Store.instance.meds, isEmpty);
    expect(find.text('No medicines yet'), findsOneWidget);
  });

  testWidgets('vitals screen filters readings and deletes with confirmation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final now = DateTime.now();
    Store.instance.vitals.addAll([
      VitalReading(type: 'bp', value1: 120, value2: 80, at: now),
      VitalReading(type: 'sugar', value1: 190, at: now, note: 'After meal'),
    ]);

    await tester.pumpWidget(const MaterialApp(home: VitalsPage()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Blood sugar: 190'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Blood pressure: 120/80'), findsOneWidget);
    expect(find.text('Blood sugar: 190'), findsOneWidget);

    await tester.tap(find.text('Sugar'));
    await tester.pumpAndSettle();

    expect(find.text('Blood pressure: 120/80'), findsNothing);
    expect(find.text('Blood sugar: 190'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(Store.instance.vitals.length, 1);
    expect(Store.instance.vitals.first.type, 'bp');
  });

  testWidgets('appointments show on screen, sort by date, and can be edited', (
    tester,
  ) async {
    final later = Appointment(
      doctor: 'Dr. Silva',
      place: 'Kandy Clinic',
      at: DateTime.now().add(const Duration(days: 10, hours: 3)),
    );
    final sooner = Appointment(
      doctor: 'Dr. Perera',
      place: 'City Hospital',
      at: DateTime.now().add(const Duration(days: 2, hours: 3)),
    );
    final store = Store.instance;
    store.appointments = [later, sooner]..sort((a, b) => a.at.compareTo(b.at));

    await tester.pumpWidget(const MaterialApp(home: AppointmentsPage()));
    await tester.pumpAndSettle();

    expect(find.text('Dr. Silva'), findsOneWidget);
    expect(find.text('Dr. Perera'), findsOneWidget);
    // The sooner appointment appears before the later one.
    final pereraY = tester.getCenter(find.text('Dr. Perera')).dy;
    final silvaY = tester.getCenter(find.text('Dr. Silva')).dy;
    expect(pereraY < silvaY, isTrue);

    // Tap Dr. Perera to open dialog and edit
    await tester.tap(find.text('Dr. Perera'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Doctor name'),
      'Dr. Perera (Cardio)',
    );
    await tester.ensureVisible(find.text('Save visit'));
    await tester.tap(find.text('Save visit'));
    await tester.pumpAndSettle();

    expect(find.text('Dr. Perera (Cardio)'), findsOneWidget);
  });

  testWidgets('emergency health card saves blood type and allergies', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: EmergencyPage()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Edit info'), 200);
    await tester.ensureVisible(find.text('Edit info'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit info'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('O+'));
    await tester.enterText(
      find.widgetWithText(TextField, 'Allergies (e.g. Penicillin, none)'),
      'Penicillin',
    );
    await tester.tap(find.text('Save health card'));
    await tester.pumpAndSettle();

    expect(Store.instance.bloodType, 'O+');
    expect(Store.instance.allergies, 'Penicillin');
    expect(find.textContaining('Penicillin'), findsOneWidget);
  });

  test('checkDayRollover clears takenToday only when calendar day changes', () async {
    final med = Medication(
      name: 'Aspirin',
      dosage: '1 pill',
      times: ['Morning'],
      takenToday: {'Morning': true},
    );
    Store.instance.meds = [med];

    final day1 = DateTime(2026, 12, 14, 22, 0);
    final rolled1 = await Store.instance.checkDayRollover(now: day1);
    expect(rolled1, isTrue);
    // Initial call records day1 and resets from empty lastDay.
    med.takenToday['Morning'] = true;

    final sameDayLater = DateTime(2026, 12, 14, 23, 55);
    final rolledSame = await Store.instance.checkDayRollover(now: sameDayLater);
    expect(rolledSame, isFalse);
    expect(med.takenToday['Morning'], isTrue);

    final nextDay = DateTime(2026, 12, 15, 7, 0);
    final rolledNext = await Store.instance.checkDayRollover(now: nextDay);
    expect(rolledNext, isTrue);
    expect(med.takenToday, isEmpty);
    // The finished day was recorded: 1 of 1 doses taken.
    expect(Store.instance.history['2026-12-14'], {'taken': 1, 'total': 1});
  });

  testWidgets('all screens render without overflow at extra large text scale', (
    tester,
  ) async {
    Languages.instance.setTextScale(1.25);
    Store.instance.textScale = 1.25;
    Store.instance.meds.add(
      Medication(
        name: 'Metformin',
        dosage: '1 tablet',
        note: 'After food',
        times: ['Morning', 'Night'],
      ),
    );
    Store.instance.appointments.add(
      Appointment(
        doctor: 'Dr. Perera',
        place: 'Colombo General Hospital',
        at: DateTime.now().add(const Duration(hours: 5)),
        note: 'Bring blood test report',
      ),
    );
    Store.instance.vitals.add(
      VitalReading(type: 'bp', value1: 135, value2: 85, at: DateTime.now()),
    );

    await tester.pumpWidget(const HealthMonitorApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Bento home: scroll to the bottom and open Emergency.
    await tester.scrollUntilVisible(find.text('Call for help'), 200);
    await tester.ensureVisible(find.text('Call for help'));
    await tester.tap(find.text('Call for help'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    // Then switch through every bottom-nav tab.
    for (final label in ['Medications', 'Vitals', 'Settings']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('first-install setup configures language, helper, and health card', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    Store.instance.setupDone = false;
    await tester.pumpWidget(const HealthMonitorApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome to My Health'), findsOneWidget);
    expect(find.text('Step 1 of 3'), findsOneWidget);

    await tester.tap(find.text('Large'));
    await tester.pump();
    expect(Store.instance.textScale, 1.125);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 3'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'What should we call you? (optional)'),
      'Amma',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Helper name'),
      'Kasun',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Helper phone number'),
      '0771234567',
    );
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Step 3 of 3'), findsOneWidget);

    await tester.tap(find.text('O+'));
    await tester.tap(find.text('Penicillin'));
    await tester.ensureVisible(find.text('Diabetes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Diabetes'));
    await tester.tap(find.text('Finish setup'));
    await tester.pumpAndSettle();

    expect(Store.instance.setupDone, isTrue);
    expect(Store.instance.userName, 'Amma');
    expect(Store.instance.emergencyName, 'Kasun');
    expect(Store.instance.emergencyPhone, '0771234567');
    expect(Store.instance.bloodType, 'O+');
    expect(Store.instance.allergies, 'Penicillin');
    expect(Store.instance.conditions, 'Diabetes');
    expect(find.textContaining('Amma!'), findsOneWidget);
    expect(find.text('Medications'), findsOneWidget);
  });

  test('Store.load triggers setup on fresh install and skips if data exists', () async {
    SharedPreferences.setMockInitialValues({});
    await Store.instance.load();
    expect(Store.instance.setupDone, isFalse);

    SharedPreferences.setMockInitialValues({'emergencyPhone': '0771234567'});
    await Store.instance.load();
    expect(Store.instance.setupDone, isTrue);
  });

  test('backup round-trip preserves all data', () async {
    final source = Store.instance;
    source.meds = [
      Medication(
        name: 'Aspirin',
        dosage: '1 pill',
        note: 'After food',
        pillsLeft: 10,
        times: ['Morning'],
        takenToday: {'Morning': true},
      ),
    ];
    source.vitals = [VitalReading(type: 'bp', value1: 130, value2: 85, at: DateTime.now())];
    source.appointments = [
      Appointment(doctor: 'Dr. Silva', place: 'Clinic', at: DateTime(2026, 12, 20, 10, 30)),
    ];
    source.history = {'2026-12-13': {'taken': 2, 'total': 3}};
    source.userName = 'Amma';
    source.emergencyName = 'Kasun';
    source.emergencyPhone = '0771234567';
    source.bloodType = 'O+';
    source.allergies = 'Penicillin';
    source.conditions = 'Diabetes';

    final map = Backup.exportMap(source);

    // Restore into a fresh store.
    SharedPreferences.setMockInitialValues({});
    await Store.instance.load();
    final target = Store.instance;
    target.meds = [];
    target.vitals = [];
    target.appointments = [];
    target.history = {};

    final ok = await Backup.importMap(map, target);
    expect(ok, isTrue);
    expect(target.meds.length, 1);
    expect(target.meds.first.name, 'Aspirin');
    expect(target.meds.first.pillsLeft, 10);
    expect(target.vitals.first.value1, 130);
    expect(target.appointments.first.doctor, 'Dr. Silva');
    expect(target.history['2026-12-13'], {'taken': 2, 'total': 3});
    expect(target.userName, 'Amma');
    expect(target.bloodType, 'O+');
  });

  test('backup rejects foreign files', () async {
    SharedPreferences.setMockInitialValues({});
    final ok = await Backup.importMap({'app': 'something-else'}, Store.instance);
    expect(ok, isFalse);
  });

  testWidgets('week screen shows seven day rows', (tester) async {
    Store.instance.meds.add(
      Medication(name: 'Aspirin', dosage: '1 pill', times: ['Morning']),
    );
    Store.instance.history['2026-12-13'] = {'taken': 2, 'total': 2};

    // Make the test surface tall enough that all seven day rows build
    // (ListView only materializes visible children).
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: WeekPage()));
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);
  });
}
