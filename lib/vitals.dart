import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import 'l10n.dart';
import 'store.dart';
import 'ui.dart';

class VitalsPage extends StatefulWidget {
  const VitalsPage({super.key});

  @override
  State<VitalsPage> createState() => _VitalsPageState();
}

class _VitalsPageState extends State<VitalsPage> {
  final store = Store.instance;

  String _readingText(VitalReading v) {
    switch (v.type) {
      case 'bp':
        return '${t('Blood pressure', 'රුධිර පීඩනය', 'இரத்த அழுத்தம்')}: ${v.value1}/${v.value2}';
      case 'sugar':
        return '${t('Blood sugar', 'රුධිර සීනි', 'இரத்த சர்க்கரை')}: ${v.value1}';
      default:
        return '${t('Heart rate', 'හෘද වේගය', 'இதயத் துடிப்பு')}: ${v.value1}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BigPage(
      title: t('My Numbers', 'මගේ අංක', 'என் எண்கள்'),
      color: kInfo,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          BigCard(
            icon: Icons.speed_rounded,
            title: t('Blood Pressure', 'රුධිර පීඩනය', 'இரத்த அழுத்தம்'),
            subtitle: t('Two numbers, like 120 over 80', 'අංක දෙකක්, උදා 120/80', 'இரண்டு எண்கள், எ.கா. 120/80'),
            color: kInfo,
            onTap: () => _openRecorder(context, 'bp'),
          ),
          BigCard(
            icon: Icons.water_drop_rounded,
            title: t('Blood Sugar', 'රුධිර සීනි', 'இரத்த சர்க்கரை'),
            subtitle: t('One number, like 100', 'එක් අංකයක්, උදා 100', 'ஒரு எண், எ.கா. 100'),
            color: const Color(0xFF6A1B9A),
            onTap: () => _openRecorder(context, 'sugar'),
          ),
          BigCard(
            icon: Icons.favorite_rounded,
            title: t('Heart Rate', 'හෘද වේගය', 'இதயத் துடிப்பு'),
            subtitle: t('Beats per minute', 'විනාඩියකට ගැසීම්', 'நிமிடத்திற்கு துடிப்புகள்'),
            color: const Color(0xFFD84315),
            onTap: () => _openRecorder(context, 'pulse'),
          ),
          const SizedBox(height: 8),
          Text(
            t('Recent readings', 'මෑත කියවීම්', 'சமீபத்திய அளவீடுகள்'),
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (store.vitals.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                t(
                  'Nothing recorded yet.\nPick one of the buttons above.',
                  'තවම කිසිවක් සටහන් කර නැත.\nඉහත බොත්තමක් තෝරන්න.',
                  'இன்னும் எதுவும் பதிவு செய்யப்படவில்லை.\nமேலே உள்ள பொத்தானைத் தேர்ந்தெடுக்கவும்.',
                ),
                style: const TextStyle(fontSize: 20, color: kTextDim),
              ),
            )
          else
            for (final v in store.vitals.take(10)) _ReadingTile(v: v, label: _readingText(v)),
          if (store.vitals.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _shareReadings(context),
                icon: const Icon(Icons.share, size: 30),
                label: Text(
                  t('Send to family', 'පවුලට යවන්න', 'குடும்பத்திற்கு அனுப்பு'),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: kInfo,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _shareReadings(BuildContext context) {
    final lines = <String>[
      t('My recent readings:', 'මගේ මෑත කියවීම්:', 'என் சமீபத்திய அளவீடுகள்:'),
      '',
      for (final v in store.vitals.take(5))
        '${_readingText(v)} (${formatWhen(v.at)})',
    ];
    SharePlus.instance.share(ShareParams(text: lines.join('\n')));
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
  final String label;

  const _ReadingTile({required this.v, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ContentCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: tintOf(kInfo),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                switch (v.type) {
                  'bp' => Icons.speed_rounded,
                  'sugar' => Icons.water_drop_rounded,
                  _ => Icons.favorite_rounded,
                },
                color: kInfo,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: kText,
                    ),
                  ),
                  Text(
                    formatWhen(v.at),
                    style: const TextStyle(fontSize: 16, color: kTextDim),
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
        return t('Blood Pressure', 'රුධිර පීඩනය', 'இரத்த அழுத்தம்');
      case 'sugar':
        return t('Blood Sugar', 'රුධිර සීනි', 'இரத்த சர்க்கரை');
      default:
        return t('Heart Rate', 'හෘද වේගය', 'இதயத் துடிப்பு');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBp = widget.type == 'bp';
    return BigPage(
      title: title,
      color: kInfo,
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _Stepper(
            label: isBp
                ? t('Top number (systolic)', 'ඉහළ අංකය', 'மேல் எண்')
                : title,
            value: v1,
            step: step1,
            onChange: (d) => setState(() => v1 = (v1 + d).clamp(20, 400)),
          ),
          if (isBp) ...[
            const SizedBox(height: 28),
            _Stepper(
              label: t('Bottom number (diastolic)', 'පහළ අංකය', 'கீழ் எண்'),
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
                  title: t('Saved!', 'සුරැකුණි!', 'சேமிக்கப்பட்டது!'),
                  message: t(
                    'Your reading was saved.',
                    'ඔබේ කියවීම සුරැකුණි.',
                    'உங்கள் அளவீடு சேமிக்கப்பட்டது.',
                  ),
                  color: kPrimary,
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: kPrimary,
                padding: const EdgeInsets.symmetric(vertical: 20),
              ),
              child: Text(
                t('Save this reading', 'මෙම කියවීම සුරකින්න', 'இந்த அளவீட்டை சேமி'),
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                t('Cancel', 'අවලංගු කරන්න', 'ரத்து செய்'),
                style: const TextStyle(fontSize: 22, color: kTextDim),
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
    return ContentCard(
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: kText,
            ),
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
                      fontSize: 54,
                      fontWeight: FontWeight.w700,
                      color: kText,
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
          backgroundColor: kInfo,
          shape: const CircleBorder(),
          padding: EdgeInsets.zero,
        ),
        child: Icon(icon, size: 40),
      ),
    );
  }
}
