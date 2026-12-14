import 'package:flutter/material.dart';

import 'store.dart';
import 'ui.dart';

class VitalsPage extends StatefulWidget {
  const VitalsPage({super.key});

  @override
  State<VitalsPage> createState() => _VitalsPageState();
}

class _VitalsPageState extends State<VitalsPage> {
  final store = Store.instance;

  @override
  Widget build(BuildContext context) {
    return BigPage(
      title: 'My Numbers',
      color: kBlue,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          BigCard(
            icon: Icons.speed_rounded,
            title: 'Blood Pressure',
            subtitle: 'Two numbers, like 120 over 80',
            color: kBlue,
            onTap: () => _openRecorder(context, 'bp'),
          ),
          BigCard(
            icon: Icons.water_drop_rounded,
            title: 'Blood Sugar',
            subtitle: 'One number, like 100',
            color: const Color(0xFF6A1B9A),
            onTap: () => _openRecorder(context, 'sugar'),
          ),
          BigCard(
            icon: Icons.favorite_rounded,
            title: 'Heart Rate',
            subtitle: 'Beats per minute',
            color: const Color(0xFFD84315),
            onTap: () => _openRecorder(context, 'pulse'),
          ),
          const SizedBox(height: 8),
          const Text(
            'Recent readings',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (store.vitals.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'Nothing recorded yet.\nPick one of the buttons above.',
                style: TextStyle(fontSize: 20, color: Color(0xFF666666)),
              ),
            )
          else
            for (final v in store.vitals.take(10)) _ReadingTile(v: v),
        ],
      ),
    );
  }

  void _openRecorder(BuildContext context, String type) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => VitalsRecorderPage(type: type)),
    );
    setState(() {});
  }
}

class _ReadingTile extends StatelessWidget {
  final VitalReading v;

  const _ReadingTile({required this.v});

  String get label {
    switch (v.type) {
      case 'bp':
        return 'Blood pressure: ${v.value1} over ${v.value2}';
      case 'sugar':
        return 'Blood sugar: ${v.value1}';
      default:
        return 'Heart rate: ${v.value1}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: kGreen, size: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  formatWhen(v.at),
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFF666666),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class VitalsRecorderPage extends StatefulWidget {
  final String type;

  const VitalsRecorderPage({super.key, required this.type});

  @override
  State<VitalsRecorderPage> createState() => _VitalsRecorderPageState();
}

class _VitalsRecorderPageState extends State<VitalsRecorderPage> {
  late int v1;
  late int v2;
  late int step1;
  late int step2;

  @override
  void initState() {
    super.initState();
    switch (widget.type) {
      case 'bp':
        v1 = 120;
        v2 = 80;
        step1 = 5;
        step2 = 5;
        break;
      case 'sugar':
        v1 = 100;
        v2 = 0;
        step1 = 5;
        step2 = 0;
        break;
      default:
        v1 = 70;
        v2 = 0;
        step1 = 2;
        step2 = 0;
    }
  }

  String get title {
    switch (widget.type) {
      case 'bp':
        return 'Blood Pressure';
      case 'sugar':
        return 'Blood Sugar';
      default:
        return 'Heart Rate';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBp = widget.type == 'bp';
    return BigPage(
      title: title,
      color: kBlue,
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _Stepper(
            label: isBp ? 'Top number (systolic)' : title,
            value: v1,
            step: step1,
            onChange: (d) => setState(() => v1 = (v1 + d).clamp(20, 400)),
          ),
          if (isBp) ...[
            const SizedBox(height: 28),
            _Stepper(
              label: 'Bottom number (diastolic)',
              value: v2,
              step: step2,
              onChange: (d) => setState(() => v2 = (v2 + d).clamp(10, 300)),
            ),
          ],
          const SizedBox(height: 36),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Store.instance.vitals.insert(
                  0,
                  VitalReading(
                    type: widget.type,
                    value1: v1,
                    value2: isBp ? v2 : 0,
                    at: DateTime.now(),
                  ),
                );
                Store.instance.saveVitals();
                Navigator.pop(context);
                showBigDialog(
                  context,
                  title: 'Saved!',
                  message: 'Your $title reading was saved.',
                  color: kGreen,
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: kGreen,
                padding: const EdgeInsets.symmetric(vertical: 20),
              ),
              child: const Text(
                'Save this reading',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cancel',
                style: TextStyle(fontSize: 22, color: Color(0xFF666666)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final String label;
  final int value;
  final int step;
  final void Function(int delta) onChange;

  const _Stepper({
    required this.label,
    required this.value,
    required this.step,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _RoundBtn(
                icon: Icons.remove,
                onPressed: () => onChange(-step),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    '$value',
                    style: const TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              _RoundBtn(icon: Icons.add, onPressed: () => onChange(step)),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _RoundBtn({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 72,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: kBlue,
          shape: const CircleBorder(),
          padding: EdgeInsets.zero,
        ),
        child: Icon(icon, size: 40),
      ),
    );
  }
}
