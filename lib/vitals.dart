import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import 'l10n.dart';
import 'store.dart';
import 'ui.dart';

typedef VitalAssessment = ({String label, Color color});

VitalAssessment assessVital(VitalReading v) {
  switch (v.type) {
    case 'bp':
      if (v.value1 < 90 || v.value2 < 60) {
        return (
          label: t('Low', 'අඩුයි', 'குறைவு'),
          color: kWarning,
        );
      }
      if (v.value1 >= 140 || v.value2 >= 90) {
        return (
          label: t(
            'High — check with doctor',
            'වැඩියි — වෛද්‍යවරයා හමුවන්න',
            'அதிகம் — மருத்துவரிடம் கேளுங்கள்',
          ),
          color: kWarning,
        );
      }
      if (v.value1 >= 130 || v.value2 >= 85) {
        return (
          label: t('Slightly high', 'ටිකක් වැඩියි', 'சற்று அதிகம்'),
          color: kWarning,
        );
      }
      return (
        label: t('Normal', 'සාමාන්‍ය', 'சாதாரணம்'),
        color: kPrimary,
      );
    case 'sugar':
      if (v.value1 < 70) {
        return (
          label: t('Low', 'අඩුයි', 'குறைவு'),
          color: kWarning,
        );
      }
      if (v.value1 >= 180) {
        return (
          label: t(
            'High — check with doctor',
            'වැඩියි — වෛද්‍යවරයා හමුවන්න',
            'அதிகம் — மருத்துவரிடம் கேளுங்கள்',
          ),
          color: kWarning,
        );
      }
      if (v.value1 >= 140) {
        return (
          label: t('Slightly high', 'ටිකක් වැඩියි', 'சற்று அதிகம்'),
          color: kWarning,
        );
      }
      return (
        label: t('Normal', 'සාමාන්‍ය', 'சாதாரணம்'),
        color: kPrimary,
      );
    default:
      if (v.value1 < 50) {
        return (
          label: t('Low', 'අඩුයි', 'குறைவு'),
          color: kWarning,
        );
      }
      if (v.value1 > 100) {
        return (
          label: t('Fast', 'වේගවත්', 'வேகமானது'),
          color: kWarning,
        );
      }
      return (
        label: t('Normal', 'සාමාන්‍ය', 'சாதாரணம்'),
        color: kPrimary,
      );
  }
}

class VitalsPage extends StatefulWidget {
  final bool showBack;
  const VitalsPage({super.key, this.showBack = true});

  @override
  State<VitalsPage> createState() => _VitalsPageState();
}

class _VitalsPageState extends State<VitalsPage> {
  final store = Store.instance;
  String _filter = 'all'; // 'all' | 'bp' | 'sugar' | 'pulse'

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

  String _latestSubtitle(String type, String fallback) {
    final latest = store.vitals.where((v) => v.type == type).firstOrNull;
    if (latest == null) return fallback;
    final val = type == 'bp' ? '${latest.value1}/${latest.value2}' : '${latest.value1}';
    final status = assessVital(latest).label;
    return t(
      'Last: $val ($status) • ${formatWhen(latest.at)}',
      'අවසාන: $val ($status) • ${formatWhen(latest.at)}',
      'கடைசி: $val ($status) • ${formatWhen(latest.at)}',
      'Terakhir: $val ($status) • ${formatWhen(latest.at)}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filter == 'all'
        ? store.vitals
        : store.vitals.where((v) => v.type == _filter).toList();

    return BigPage(
      title: t('My Numbers', 'මගේ අංක', 'என் எண்கள்'),
      color: kInfo,
      showBack: widget.showBack,
      speech: [
        t(
          '${store.vitals.length} readings saved.',
          'කියවීම් ${store.vitals.length} ක් සුරකින ඇත.',
          '${store.vitals.length} அளவீடுகள் சேமிக்கப்பட்டுள்ளன.',
        ),
        for (final v in store.vitals.take(5))
          '${switch (v.type) { 'bp' => t('Blood pressure', 'රුධිර පීඩනය', 'இரத்த அழுத்தம்'), 'sugar' => t('Blood sugar', 'රුධිර සීනි', 'இரத்த சர்க்கரை'), _ => t('Heart rate', 'හෘද වේගය', 'இதயத் துடிப்பு') }}: ${v.type == 'bp' ? '${v.value1} ${t('over', 'ට', 'மேல்')} ${v.value2}' : '${v.value1}'}, ${formatWhen(v.at)}',
      ].join(' '),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          BigCard(
            icon: Icons.speed_rounded,
            title: t('Blood Pressure', 'රුධිර පීඩනය', 'இரத்த அழுத்தம்'),
            subtitle: _latestSubtitle(
              'bp',
              t('Two numbers, like 120 over 80', 'අංක දෙකක්, උදා 120/80', 'இரண்டு எண்கள், எ.கா. 120/80'),
            ),
            color: kInfo,
            onTap: () => _openRecorder(context, 'bp'),
          ),
          BigCard(
            icon: Icons.water_drop_rounded,
            title: t('Blood Sugar', 'රුධිර සීනි', 'இரத்த சர்க்கரை'),
            subtitle: _latestSubtitle(
              'sugar',
              t('One number, like 100', 'එක් අංකයක්, උදා 100', 'ஒரு எண், எ.கா. 100'),
            ),
            color: const Color(0xFF6A1B9A),
            onTap: () => _openRecorder(context, 'sugar'),
          ),
          BigCard(
            icon: Icons.favorite_rounded,
            title: t('Heart Rate', 'හෘද වේගය', 'இதயத் துடிப்பு'),
            subtitle: _latestSubtitle(
              'pulse',
              t('Beats per minute', 'විනාඩියකට ගැසීම්', 'நிமிடத்திற்கு துடிப்புகள்'),
            ),
            color: const Color(0xFFD84315),
            onTap: () => _openRecorder(context, 'pulse'),
          ),
          const SizedBox(height: 8),
          Text(
            t('Recent readings', 'මෑත කියවීම්', 'சமீபத்திய அளவீடுகள்'),
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          if (store.vitals.isNotEmpty) ...[
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (key, label) in [
                    ('all', t('All', 'සියල්ල', 'அனைத்தும்')),
                    ('bp', t('BP', 'පීඩනය', 'அழுத்தம்')),
                    ('sugar', t('Sugar', 'සීනි', 'சர்க்கரை')),
                    ('pulse', t('Heart', 'හෘදය', 'இதயம்')),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(label, style: TextStyle(fontSize: 18)),
                        selected: _filter == key,
                        onSelected: (_) => setState(() => _filter = key),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (filtered.length >= 2) ...[
            _VitalsChart(
              readings: (_filter == 'all'
                      ? store.vitals.where((v) => v.type == 'bp')
                      : filtered)
                  .take(7)
                  .toList()
                  .reversed
                  .toList(),
              label: _filter == 'all'
                  ? t('Blood pressure', 'රුධිර පීඩනය', 'இரத்த அழுத்தம்')
                  : switch (_filter) {
                      'bp' => t('Blood pressure', 'රුධිර පීඩනය', 'இரத்த அழுத்தம்'),
                      'sugar' => t('Blood sugar', 'රුධිර සීනි', 'இரத்த சர்க்கரை'),
                      _ => t('Heart rate', 'හෘද වේගය', 'இதயத் துடிப்பு'),
                    },
            ),
            const SizedBox(height: 16),
          ],
          if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                store.vitals.isEmpty
                    ? t(
                        'Nothing recorded yet.\nPick one of the buttons above.',
                        'තවම කිසිවක් සටහන් කර නැත.\nඉහත බොත්තමක් තෝරන්න.',
                        'இன்னும் எதுவும் பதிவு செய்யப்படவில்லை.\nமேலே உள்ள பொத்தானைத் தேர்ந்தெடுக்கவும்.',
                      )
                    : t(
                        'No readings in this category yet.',
                        'මෙම වර්ගයේ කියවීම් තවම නැත.',
                        'இந்த பிரிவில் இன்னும் அளவீடுகள் இல்லை.',
                      ),
                style: TextStyle(fontSize: 20, color: kTextDim),
              ),
            )
          else
            for (final v in filtered.take(15))
              _ReadingTile(
                v: v,
                label: _readingText(v),
                onDelete: () => _deleteReading(v),
              ),
          if (store.vitals.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              t(
                'Range labels are a general guide only.',
                'පරාස සලකුණු සාමාන්‍ය මගපෙන්වීමක් පමණි.',
                'அளவு குறிப்புகள் பொதுவான வழிகாட்டி மட்டுமே.',
              ),
              style: TextStyle(fontSize: 15, color: kTextDim),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _shareReadings(context),
                icon: Icon(Icons.share, size: 30),
                label: Text(
                  t('Send to family', 'පවුලට යවන්න', 'குடும்பத்திற்கு அனுப்பு'),
                  style: TextStyle(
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

  Future<void> _deleteReading(VitalReading v) async {
    final confirmed = await showConfirmDialog(
      context,
      title: t('Delete this reading?', 'මෙම කියවීම මකන්නද?', 'இந்த அளவீட்டை நீக்கவா?'),
      message: '${_readingText(v)}\n${formatWhen(v.at)}',
      confirmLabel: t('Delete', 'මකන්න', 'நீக்கு'),
    );
    if (!confirmed) return;
    store.vitals.remove(v);
    await store.saveVitals();
    if (mounted) setState(() {});
  }

  void _shareReadings(BuildContext context) {
    final totalDoses = store.meds.fold<int>(0, (s, m) => s + m.times.length);
    var takenDoses = 0;
    for (final m in store.meds) {
      for (final slot in m.times) {
        if (m.takenToday[slot] == true) takenDoses++;
      }
    }
    final lines = <String>[
      t('My recent health summary:', 'මගේ මෑත සෞඛ්‍ය සාරාංශය:', 'என் சமீபத்திய உடல்நல சுருக்கம்:'),
      '',
      for (final v in store.vitals.take(8))
        '• ${_readingText(v)} [${assessVital(v).label}]${v.note.isNotEmpty ? ' (${v.note})' : ''} — ${formatWhen(v.at)}',
      if (totalDoses > 0) ...[
        '',
        t(
          'Medicines today: $takenDoses of $totalDoses taken',
          'අද ඖෂධ: $takenDoses/$totalDoses ගෙන ඇත',
          'இன்றைய மருந்துகள்: $takenDoses/$totalDoses எடுக்கப்பட்டது',
        ),
      ],
    ];
    SharePlus.instance.share(ShareParams(text: lines.join('\n')));
  }

  void _openRecorder(BuildContext context, String type) async {
    tapFeedback();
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
  final VoidCallback onDelete;

  const _ReadingTile({
    required this.v,
    required this.label,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final status = assessVital(v);
    final catColor = switch (v.type) {
      'bp' => kInfo,
      'sugar' => const Color(0xFF6A1B9A),
      _ => const Color(0xFFD84315),
    };
    final unit = switch (v.type) {
      'bp' => 'mmHg',
      'sugar' => 'mg/dL',
      _ => 'bpm',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ContentCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: tintOf(catColor),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                switch (v.type) {
                  'bp' => Icons.speed_rounded,
                  'sugar' => Icons.water_drop_rounded,
                  _ => Icons.favorite_rounded,
                },
                color: catColor,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: kText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        unit,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: kTextDim,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: tintOf(status.color),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          status.label,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: status.color,
                          ),
                        ),
                      ),
                      if (v.note.isNotEmpty)
                        Text(
                          v.note,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: kTextDim,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatWhen(v.at),
                    style: TextStyle(fontSize: 16, color: kTextDim),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onDelete,
              icon: Icon(Icons.delete_outline, size: 26),
              color: kTextDim,
              tooltip: t('Delete', 'මකන්න', 'நீக்கு'),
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
  String note = '';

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

  List<String> get _contextChoices {
    if (widget.type == 'sugar') {
      return [
        t('Before meal', 'කෑමට පෙර', 'உணவுக்கு முன்'),
        t('After meal', 'කෑමෙන් පසු', 'உணவுக்குப் பிறகு'),
      ];
    }
    return [
      t('Resting', 'විවේකයෙන්', 'ஓய்வில்'),
      t('After walking', 'ඇවිදීමෙන් පසු', 'நடந்த பிறகு'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isBp = widget.type == 'bp';
    final preview = VitalReading(
      type: widget.type,
      value1: v1,
      value2: isBp ? v2 : 0,
      at: DateTime.now(),
      note: note,
    );
    final status = assessVital(preview);

    final unit = switch (widget.type) {
      'bp' => 'mmHg',
      'sugar' => 'mg/dL',
      _ => 'bpm',
    };

    return BigPage(
      title: title,
      color: kInfo,
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _Stepper(
                  label: isBp
                      ? t('Top number (systolic)', 'ඉහළ අංකය', 'மேல் எண்')
                      : title,
                  unit: unit,
                  value: v1,
                  step: step1,
                  onChange: (d) => setState(() => v1 = (v1 + d).clamp(20, 400)),
                ),
                if (isBp) ...[
                  const SizedBox(height: 12),
                  _Stepper(
                    label: t('Bottom number (diastolic)', 'පහළ අංකය', 'கீழ் எண்'),
                    unit: unit,
                    value: v2,
                    step: step2,
                    onChange: (d) => setState(() => v2 = (v2 + d).clamp(10, 300)),
                  ),
                ],
                const SizedBox(height: 12),
                ContentCard(
                  borderColor: status.color.withAlpha(80),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            status.color == kPrimary
                                ? Icons.check_circle_rounded
                                : Icons.info_rounded,
                            color: status.color,
                            size: 26,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              status.label,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: status.color,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _RangeGauge(reading: preview),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    for (final choice in _contextChoices)
                      ChoiceChip(
                        label: Text(choice, style: TextStyle(fontSize: 18)),
                        selected: note == choice,
                        onSelected: (sel) => setState(() => note = sel ? choice : ''),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      t('Cancel', 'අවලංගු කරන්න', 'ரத்து செய்'),
                      style: TextStyle(fontSize: 20, color: kTextDim),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: BoxDecoration(
                color: kCard,
                border: Border(top: BorderSide(color: kBorder)),
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    tapFeedback();
                    Store.instance.vitals.insert(0, preview);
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
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    t('Save this reading', 'මෙම කියවීම සුරකින්න', 'இந்த அளவீட்டை சேமி'),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RangeGauge extends StatelessWidget {
  final VitalReading reading;

  const _RangeGauge({required this.reading});

  double _markerFraction() {
    switch (reading.type) {
      case 'bp':
        final v = reading.value1;
        if (v < 90) return (v / 90 * 0.25).clamp(0.05, 0.24);
        if (v < 130) return 0.25 + ((v - 90) / 40) * 0.45;
        return (0.70 + ((v - 130) / 50) * 0.30).clamp(0.70, 0.96);
      case 'sugar':
        final v = reading.value1;
        if (v < 70) return (v / 70 * 0.25).clamp(0.05, 0.24);
        if (v < 140) return 0.25 + ((v - 70) / 70) * 0.45;
        return (0.70 + ((v - 140) / 80) * 0.30).clamp(0.70, 0.96);
      default:
        final v = reading.value1;
        if (v < 50) return (v / 50 * 0.25).clamp(0.05, 0.24);
        if (v <= 100) return 0.25 + ((v - 50) / 50) * 0.45;
        return (0.70 + ((v - 100) / 50) * 0.30).clamp(0.70, 0.96);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pos = _markerFraction();
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final markerLeft = (pos * width - 8).clamp(0.0, width - 16);
        return SizedBox(
          height: 18,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 25,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: Color(0xFFF3D19E),
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: 45,
                    child: Container(
                      height: 8,
                      color: const Color(0xFF9ED4C8),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: 30,
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: Color(0xFFF3D19E),
                        borderRadius: BorderRadius.horizontal(
                          right: Radius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                left: markerLeft,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: kText,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: const [
                      BoxShadow(color: Color(0x33000000), blurRadius: 3),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Stepper extends StatelessWidget {
  final String label;
  final String unit;
  final int value;
  final int step;
  final void Function(int delta) onChange;

  const _Stepper({
    required this.label,
    required this.unit,
    required this.value,
    required this.step,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    return ContentCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: kText,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _RoundBtn(
                icon: Icons.remove,
                onPressed: () {
                  tapFeedback();
                  onChange(-step);
                },
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '$value',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w700,
                        color: kText,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      unit,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: kTextDim,
                      ),
                    ),
                  ],
                ),
              ),
              _RoundBtn(
                icon: Icons.add,
                onPressed: () {
                  tapFeedback();
                  onChange(step);
                },
              ),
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

// Simple bar chart of the last N readings, colored by status.
class _VitalsChart extends StatelessWidget {
  final List<VitalReading> readings; // oldest -> newest
  final String label;

  const _VitalsChart({required this.readings, required this.label});

  double _value(VitalReading v) => v.value1.toDouble();

  @override
  Widget build(BuildContext context) {
    final values = readings.map(_value).toList();
    final lo = values.reduce((a, b) => a < b ? a : b);
    final hi = values.reduce((a, b) => a > b ? a : b);
    final spread = (hi - lo).abs();
    // Keep bars visually distinct even when values are nearly equal.
    final pad = spread < 10 ? (10 - spread) / 2 : spread * 0.12;
    final min = lo - pad;
    final max = hi + pad;
    final latest = readings.last;

    return ContentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label · ${t('Last 7', 'අවසාන 7', 'கடைசி 7')}',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: kText,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final v in readings)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Tooltip(
                        message:
                            '${_value(v).round()} · ${formatWhen(v.at)}',
                        child: LayoutBuilder(
                          builder: (context, box) {
                            final frac =
                                ((_value(v) - min) / (max - min)).clamp(0.2, 1.0);
                            return Align(
                              alignment: Alignment.bottomCenter,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 400),
                                width: double.infinity,
                                height: box.maxHeight * frac,
                                decoration: BoxDecoration(
                                  color: assessVital(v).color,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(10),
                                  ),
                                ),
                                alignment: Alignment.topCenter,
                                padding: const EdgeInsets.only(top: 4),
                                child: v == latest
                                    ? Text(
                                        _value(v).round().toString(),
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: kText,
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            );
                          },
                        ),
                      ),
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
