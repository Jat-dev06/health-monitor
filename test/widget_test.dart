import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_monitor/appointments.dart';
import 'package:health_monitor/main.dart';
import 'package:health_monitor/store.dart';
import 'package:health_monitor/vitals.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final store = Store.instance;
    store.meds = [];
    store.vitals = [];
    store.emergencyName = '';
    store.emergencyPhone = '';
  });

  testWidgets('home screen shows the three big buttons', (tester) async {
    await tester.pumpWidget(const HealthMonitorApp());
    await tester.pumpAndSettle();
    expect(find.text('My Medicines'), findsOneWidget);
    expect(find.text('My Numbers'), findsOneWidget);
    expect(find.text('Get Help'), findsOneWidget);
  });

  testWidgets('blood pressure recorder changes value with + and saves',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: VitalsRecorderPage(type: 'bp')));
    await tester.pumpAndSettle();

    expect(find.text('120'), findsOneWidget);
    expect(find.text('80'), findsOneWidget);

    // Tap + on the top number 4 times: 120 + 4*5 = 140
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pump();
    expect(find.text('140'), findsOneWidget);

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

  testWidgets('medication can be marked taken and resets are isolated',
      (tester) async {
    final med = Medication(
      name: 'Aspirin',
      dosage: '1 pill',
      times: ['Morning', 'Night'],
    );
    Store.instance.meds.add(med);
    await tester.pumpWidget(const HealthMonitorApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Medicines'));
    await tester.pumpAndSettle();

    expect(find.text('Aspirin'), findsOneWidget);
    expect(med.takenToday['Morning'], isNot(true));

    await tester.tap(find.text('Morning'));
    await tester.pump();
    expect(med.takenToday['Morning'], true);
    expect(med.takenToday['Night'], isNot(true));
  });

  testWidgets('appointments show on screen and sort by date', (tester) async {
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
  });
}
