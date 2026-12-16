import 'package:flutter/material.dart';

import 'l10n.dart';
import 'notifications.dart';
import 'store.dart';
import 'ui.dart';
import 'week.dart';

class MedsPage extends StatefulWidget {
  final bool showBack;
  const MedsPage({super.key, this.showBack = true});

  @override
  State<MedsPage> createState() => _MedsPageState();
}

class _MedsPageState extends State<MedsPage> {
  final store = Store.instance;

  @override
  Widget build(BuildContext context) {
    final activeSlot = currentDaySlot();
    final dueNowMeds = store.meds
        .where((m) => m.times.contains(activeSlot) && m.takenToday[activeSlot] != true)
        .toList();
    final totalDoses = store.meds.fold<int>(0, (s, m) => s + m.times.length);
    var missedDoses = 0;
    for (final m in store.meds) {
      for (final slot in m.times) {
        final idx = daySlots.indexOf(slot);
        if (idx != -1 &&
            idx < daySlots.indexOf(activeSlot) &&
            m.takenToday[slot] != true) {
          missedDoses++;
        }
      }
    }
    var takenDoses = 0;
    for (final m in store.meds) {
      for (final slot in m.times) {
        if (m.takenToday[slot] == true) takenDoses++;
      }
    }

    final speechParts = <String>[
      t(
        '$takenDoses of $totalDoses doses taken today.',
        'අද $totalDoses න් $takenDoses ක් ගත්තා.',
        'இன்று $totalDoses இல் $takenDoses எடுத்தப்பட்டது.',
      ),
      for (final m in store.meds)
        '${m.name}, ${m.dosage}: '
            '${m.times.map((s) => '${slotLabel(s)}${m.takenToday[s] == true ? t(' — taken', ' — ගත්', ' — எடுத்த') : ''}').join(', ')}',
    ];

    return BigPage(
      title: t('My Medicines', 'මගේ ඖෂධ', 'என் மருந்துகள்'),
      color: kPrimary,
      showBack: widget.showBack,
      speech: speechParts.join(' '),
      body: store.meds.isEmpty
          ? EmptyMeds(onAdded: () => setState(() {}))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (totalDoses > 0) ...[
                  _MedsProgressCard(
                    taken: takenDoses,
                    total: totalDoses,
                    activeSlot: activeSlot,
                    missed: missedDoses,
                  ),
                  const SizedBox(height: 16),
                ],
                if (dueNowMeds.length >= 2)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          tapFeedback();
                          for (final m in dueNowMeds) {
                            if (m.takenToday[activeSlot] != true &&
                                m.pillsLeft != null &&
                                m.pillsLeft! > 0) {
                              m.pillsLeft = m.pillsLeft! - 1;
                            }
                            m.takenToday[activeSlot] = true;
                          }
                          Notifications.instance.cancelFollowUp(activeSlot);
                          store.saveMeds();
                          setState(() {});
                        },
                        icon: Icon(Icons.done_all_rounded, size: 28),
                        label: Text(
                          t(
                            'Mark all ${slotLabel(activeSlot)} pills taken (${dueNowMeds.length})',
                            '${slotLabel(activeSlot)} ඖෂධ සියල්ල ගත් බව සලකුණු කරන්න (${dueNowMeds.length})',
                            '${slotLabel(activeSlot)} மருந்துகள் அனைத்தும் எடுத்ததாக குறி (${dueNowMeds.length})',
                            'Tandakan semua pil ${slotLabel(activeSlot)} diambil (${dueNowMeds.length})',
                          ),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: kPrimary,
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 18,
                          ),
                        ),
                      ),
                    ),
                  ),
                for (final med in store.meds)
                  MedCard(
                    med: med,
                    activeSlot: activeSlot,
                    onChanged: () => setState(() {}),
                    onEdit: () => _showMedSheet(
                      context,
                      existing: med,
                      onSaved: () => setState(() {}),
                    ),
                  ),
                const SizedBox(height: 12),
                _AddMedButton(
                  onPressed: () => _showMedSheet(
                    context,
                    onSaved: () => setState(() {}),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _showReminderTimesSheet(
                      context,
                      onSaved: () => setState(() {}),
                    ),
                    icon: Icon(
                      Icons.notifications_active_outlined,
                      size: 26,
                      color: kPrimary,
                    ),
                    label: Text(
                      t(
                        'Reminder times',
                        'සිහිත්තම් වේලාවන්',
                        'நினைவூட்டல் நேரங்கள்',
                      ),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: kPrimary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: kPrimary, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      tapFeedback();
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const WeekPage()),
                      );
                    },
                    icon: Icon(
                      Icons.insights_rounded,
                      size: 26,
                      color: kPrimary,
                    ),
                    label: Text(
                      t('This week', 'මෙම සතිය', 'இந்த வாரம்'),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: kPrimary,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: kPrimary, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class EmptyMeds extends StatelessWidget {
  final VoidCallback onAdded;

  const EmptyMeds({super.key, required this.onAdded});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            EmptyStateIcon(
              icon: Icons.medication_rounded,
              color: kPrimary,
            ),
            const SizedBox(height: 24),
            Text(
              t('No medicines yet', 'තවම ඖෂධ නැත', 'இன்னும் மருந்துகள் இல்லை'),
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              t(
                'Ask a family member to add\nyour medicines here.',
                'ඔබේ ඖෂධ මෙහි එකතු කිරීමට\nපවුලේ සාමාජිකයෙකුගෙන් ඉල්ලන්න.',
                'உங்கள் மருந்துகளை இங்கே\nசேர்க்க குடும்பத்தினரிடம் கேளுங்கள்.',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, color: kTextDim),
            ),
            const SizedBox(height: 30),
            _AddMedButton(
              onPressed: () => _showMedSheet(context, onSaved: onAdded),
            ),
          ],
        ),
      ),
    );
  }
}

class MedCard extends StatelessWidget {
  final Medication med;
  final String activeSlot;
  final VoidCallback onChanged;
  final VoidCallback onEdit;

  const MedCard({
    super.key,
    required this.med,
    required this.activeSlot,
    required this.onChanged,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final orderedSlots = [
      for (final s in daySlots)
        if (med.times.contains(s)) s,
    ];
    final allTaken =
        orderedSlots.isNotEmpty &&
        orderedSlots.every((s) => med.takenToday[s] == true);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ContentCard(
        borderColor: allTaken ? const Color(0xFFBFDCD5) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        med.name,
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          color: kText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        med.dosage,
                        style: TextStyle(fontSize: 19, color: kTextDim),
                      ),
                      if (med.note.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: kPrimary,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                med.note,
                                style: TextStyle(
                                  fontSize: 17,
                                  color: kPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (med.pillsLeft != null) ...[
                        const SizedBox(height: 6),
                        _SupplyBadge(pillsLeft: med.pillsLeft!),
                      ],
                      if (med.alarm) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: tintOf(kEmergency),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.alarm_on_rounded,
                                size: 18,
                                color: kEmergency,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                t('Loud alarm', 'හඩ් අනතුරු ඇඟවීම', 'சத்தமான அலாரம்'),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: kEmergency,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  icon: Icon(Icons.edit_outlined, size: 28),
                  color: kTextDim,
                  tooltip: t('Edit medicine', 'ඖෂධය වෙනස් කරන්න', 'மருந்தை திருத்து'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final slot in orderedSlots)
                  _SlotButton(
                    med: med,
                    slot: slot,
                    activeSlot: activeSlot,
                    isDueNow: slot == activeSlot && med.takenToday[slot] != true,
                    onChanged: onChanged,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SlotButton extends StatelessWidget {
  final Medication med;
  final String slot;
  final String activeSlot;
  final bool isDueNow;
  final VoidCallback onChanged;

  const _SlotButton({
    required this.med,
    required this.slot,
    required this.activeSlot,
    required this.isDueNow,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final taken = med.takenToday[slot] == true;
    final label = slotLabel(slot);
    final slotIdx = daySlots.indexOf(slot);
    final missed =
        !taken && !isDueNow && slotIdx != -1 && slotIdx < daySlots.indexOf(activeSlot);
    final borderColor = taken
        ? kPrimary
        : missed
        ? kWarning
        : isDueNow
        ? kWarning
        : kBorder;
    final bgColor = taken
        ? tintOf(kPrimary)
        : missed
        ? tintOf(kWarning)
        : isDueNow
        ? tintOf(kWarning)
        : kCard;

    return OutlinedButton.icon(
      onPressed: () {
        tapFeedback();
        final nextTaken = !taken;
        med.takenToday[slot] = nextTaken;
        if (med.pillsLeft != null) {
          if (nextTaken && med.pillsLeft! > 0) {
            med.pillsLeft = med.pillsLeft! - 1;
          } else if (!nextTaken) {
            med.pillsLeft = med.pillsLeft! + 1;
          }
        }
        if (nextTaken &&
            Store.instance.meds
                .where((m) => m.times.contains(slot))
                .every((m) => m.takenToday[slot] == true)) {
          Notifications.instance.cancelFollowUp(slot);
        }
        Store.instance.saveMeds();
        onChanged();
      },
      icon: Icon(
        taken
            ? Icons.check_circle
            : missed
            ? Icons.error_outline_rounded
            : slotIcon(slot),
        size: 26,
        color: taken
            ? kPrimary
            : missed || isDueNow
            ? kWarning
            : kTextDim,
      ),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w700,
              color: taken
                  ? kPrimary
                  : missed || isDueNow
                  ? kWarning
                  : kText,
            ),
          ),
          if (missed) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: tintOf(kWarning),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                t('MISSED', 'මඟහැරුණු', 'தவறியது'),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: kWarning,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ],
      ),
      style: OutlinedButton.styleFrom(
        backgroundColor: bgColor,
        side: BorderSide(color: borderColor, width: isDueNow && !taken ? 2 : 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}

class _AddMedButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _AddMedButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(Icons.add, size: 32),
        label: Text(
          t('Add a medicine', 'ඖෂධයක් එකතු කරන්න', 'மருந்து சேர்'),
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: kPrimary,
          padding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }
}

class _MedsProgressCard extends StatelessWidget {
  final int taken;
  final int total;
  final String activeSlot;
  final int missed;

  const _MedsProgressCard({
    required this.taken,
    required this.total,
    required this.activeSlot,
    required this.missed,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : (taken / total).clamp(0.0, 1.0);
    return ContentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Progress ring
              SizedBox(
                width: 62,
                height: 62,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: ratio,
                      strokeWidth: 7,
                      strokeCap: StrokeCap.round,
                      color: kPrimary,
                      backgroundColor: tintOf(kPrimary),
                    ),
                    Text(
                      total == 0 ? '–' : '$taken/$total',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: kText,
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
                      t(
                        '$taken of $total taken today',
                        'අද $taken/$total ගෙන ඇත',
                        'இன்று $taken/$total எடுக்கப்பட்டது',
                      ),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: kText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        // Active slot chip
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: tintOf(kPrimary),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                slotIcon(activeSlot),
                                size: 17,
                                color: kPrimary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                slotLabel(activeSlot),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: kPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Missed chip
                        if (missed > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: tintOf(kWarning),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.error_outline_rounded,
                                  size: 17,
                                  color: kWarning,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  t(
                                    '$missed missed',
                                    '$missed මඟහැරුණු',
                                    '$missed தவறியது',
                                  ),
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: kWarning,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SupplyBadge extends StatelessWidget {
  final int pillsLeft;

  const _SupplyBadge({required this.pillsLeft});

  @override
  Widget build(BuildContext context) {
    final low = pillsLeft <= 5;
    final color = low ? kWarning : kTextDim;
    final text = pillsLeft == 0
        ? t('Out of pills — refill now', 'පෙති අවසන් — නැවත ගන්න', 'மாத்திரைகள் முடிந்தன — மீண்டும் வாங்கவும்')
        : low
        ? t('Only $pillsLeft left — refill soon', 'තව $pillsLeft පමණයි — ඉක්මනින් ගන්න', 'இன்னும் $pillsLeft மட்டுமே — விரைவில் வாங்கவும்')
        : t('$pillsLeft pills left', 'පෙති $pillsLeft ඉතිරියි', '$pillsLeft மாத்திரைகள் உள்ளன');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: low ? tintOf(kWarning) : kBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 15,
          fontWeight: low ? FontWeight.w700 : FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

void _showReminderTimesSheet(
  BuildContext context, {
  required VoidCallback onSaved,
}) {
  final hours = Map<String, int>.from(Store.instance.slotHours);
  const bounds = {
    'Morning': (5, 11),
    'Noon': (11, 15),
    'Evening': (16, 20),
    'Night': (19, 23),
  };

  String formatHour(int h) {
    final h12 = h == 0 ? 12 : (h > 12 ? h - 12 : h);
    return '$h12:00 ${h < 12 ? 'AM' : 'PM'}';
  }

  showBigSheet(
    context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('Reminder times', 'සිහිත්තම් වේලාවන්', 'நினைவூட்டல் நேரங்கள்'),
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            t(
              'Pick the hour for each daily reminder.',
              'දිනපතා සිහිත්තම් සඳහා වේලාව තෝරන්න.',
              'தினசரி நினைவூட்டலுக்கான நேரத்தைத் தேர்ந்தெடுக்கவும்.',
            ),
            style: TextStyle(fontSize: 17, color: kTextDim),
          ),
          const SizedBox(height: 18),
          for (final slot in daySlots) ...[
            Builder(
              builder: (_) {
                final (minH, maxH) = bounds[slot]!;
                final h = hours[slot] ?? defaultSlotHours[slot]!;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ContentCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(slotIcon(slot), color: kPrimary, size: 28),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                slotLabel(slot),
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                formatHour(h),
                                style: TextStyle(
                                  fontSize: 18,
                                  color: kPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: h > minH
                              ? () => setSheet(() => hours[slot] = h - 1)
                              : null,
                          icon: Icon(Icons.remove_circle_outline, size: 32),
                          color: kPrimary,
                        ),
                        IconButton(
                          onPressed: h < maxH
                              ? () => setSheet(() => hours[slot] = h + 1)
                              : null,
                          icon: Icon(Icons.add_circle_outline, size: 32),
                          color: kPrimary,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Store.instance.slotHours = hours;
                Store.instance.saveSlotHours();
                Notifications.instance.rescheduleAll();
                Navigator.pop(ctx);
                onSaved();
              },
              style: FilledButton.styleFrom(backgroundColor: kPrimary),
              child: Text(t('Save times', 'වේලාවන් සුරකින්න', 'நேரங்களை சேமி')),
            ),
          ),
        ],
      ),
    ),
  );
}

void _showMedSheet(
  BuildContext context, {
  Medication? existing,
  required VoidCallback onSaved,
}) {
  final nameCtrl = TextEditingController(text: existing?.name ?? '');
  final doseCtrl = TextEditingController(text: existing?.dosage ?? '');
  final noteCtrl = TextEditingController(text: existing?.note ?? '');
  final supplyCtrl = TextEditingController(
    text: existing?.pillsLeft != null ? '${existing!.pillsLeft}' : '',
  );
  final selected = <String>{...?existing?.times};
  var alarmOn = existing?.alarm ?? false;
  final quickNotes = [
    t('After food', 'කෑමෙන් පසු', 'உணவுக்குப் பிறகு'),
    t('Before food', 'කෑමට පෙර', 'உணவுக்கு முன்'),
    t('With water', 'වතුර සමඟ', 'தண்ணீருடன்'),
  ];

  showBigSheet(
    context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            Text(
              existing == null
                  ? t('New medicine', 'නව ඖෂධයක්', 'புதிய மருந்து')
                  : t('Edit medicine', 'ඖෂධය වෙනස් කරන්න', 'மருந்தை திருத்து'),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: nameCtrl,
              style: TextStyle(fontSize: 22),
              decoration: InputDecoration(
                labelText: t('Medicine name', 'ඖෂධයේ නම', 'மருந்தின் பெயர்'),
                labelStyle: TextStyle(fontSize: 20),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: doseCtrl,
              style: TextStyle(fontSize: 22),
              decoration: InputDecoration(
                labelText: t(
                  'How much? (e.g. 1 pill)',
                  'කොපමණද? (උදා: පෙති 1)',
                  'எவ்வளவு? (எ.கா: 1 மாத்திரை)',
                ),
                labelStyle: TextStyle(fontSize: 20),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: noteCtrl,
              style: TextStyle(fontSize: 21),
              decoration: InputDecoration(
                labelText: t(
                  'Instructions (optional)',
                  'උපදෙස් (අවශ්‍ය නම්)',
                  'வழிமுறைகள் (விருப்பம்)',
                ),
                labelStyle: TextStyle(fontSize: 19),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final hint in quickNotes)
                  ActionChip(
                    label: Text(hint, style: TextStyle(fontSize: 17)),
                    onPressed: () => setSheet(() => noteCtrl.text = hint),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: supplyCtrl,
              style: TextStyle(fontSize: 21),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: t(
                  'Pills in bottle (optional)',
                  'බෝතලයේ පෙති ගණන (අවශ්‍ය නම්)',
                  'பாட்டிலில் உள்ள மாத்திரைகள் (விருப்பம்)',
                ),
                labelStyle: TextStyle(fontSize: 19),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Material(
              type: MaterialType.transparency,
              child: SwitchListTile(
              value: alarmOn,
              onChanged: (v) => setSheet(() => alarmOn = v),
              activeThumbColor: kEmergency,
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              title: Text(
                t('Loud alarm', 'හඩ් අනතුරු ඇඟවීම', 'சத்தமான அலாரம்'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: kText,
                ),
              ),
              subtitle: Text(
                t(
                  'Rings loudly until stopped — for medicines that must never be missed.',
                  'නවත්වන තුරු හඩ් නඟා නාද කරයි — කිසිවිටෙක මඟ නොහැරිය යුතු ඖෂධ සඳහා.',
                  'நிற்கும் வரை சத்தமாக ஒலிக்கும் — எப்பக்காவது தவறக்கூடாத மருந்துகளுக்கு.',
                ),
                style: TextStyle(fontSize: 16, color: kTextDim),
              ),
            ),
            ),
            const SizedBox(height: 12),
            Text(
              t('When to take it?', 'කවදාද ගන්නේ?', 'எப்போது எடுக்க வேண்டும்?'),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final slot in daySlots)
                  FilterChip(
                    label: Text(
                      '${slotLabel(slot)} (${slotTimeHint(slot)})',
                      style: TextStyle(fontSize: 18),
                    ),
                    selected: selected.contains(slot),
                    onSelected: (v) =>
                        setSheet(() => v ? selected.add(slot) : selected.remove(slot)),
                    labelPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty || selected.isEmpty) {
                    showBigDialog(
                      ctx,
                      title: t('Almost there', 'ටිකක් ඉතුරුයි', 'இன்னும் கொஞ்சம்'),
                      message: t(
                        'Please write the medicine name and pick at least one time of day.',
                        'කරුණාකර ඖෂධයේ නම ලියා දිනක වේලාවක් අඩුවෙන් එකක්වත් තෝරන්න.',
                        'மருந்தின் பெயரை எழுதி, நாளில் ஒரு நேரத்தையாவது தேர்ந்தெடுக்கவும்.',
                      ),
                      color: kEmergency,
                    );
                    return;
                  }
                  final ordered = [
                    for (final s in daySlots)
                      if (selected.contains(s)) s,
                  ];
                  final dosageText = doseCtrl.text.trim().isEmpty
                      ? t('As directed', 'නියම කළ පරිදි', 'பரிந்துரைக்கப்பட்டபடி')
                      : doseCtrl.text.trim();
                  final noteText = noteCtrl.text.trim();
                  final parsedSupply = int.tryParse(supplyCtrl.text.trim());
                  final pillsLeft = (parsedSupply != null && parsedSupply >= 0)
                      ? parsedSupply
                      : null;

                  if (existing != null) {
                    existing.name = nameCtrl.text.trim();
                    existing.dosage = dosageText;
                    existing.note = noteText;
                    existing.pillsLeft = pillsLeft;
                    existing.alarm = alarmOn;
                    existing.times = ordered;
                    existing.takenToday.removeWhere(
                      (k, _) => !ordered.contains(k),
                    );
                  } else {
                    Store.instance.meds.add(
                      Medication(
                        name: nameCtrl.text.trim(),
                        dosage: dosageText,
                        note: noteText,
                        pillsLeft: pillsLeft,
                        alarm: alarmOn,
                        times: ordered,
                      ),
                    );
                  }
                  Store.instance.saveMeds();
                  Notifications.instance.rescheduleAll();
                  Navigator.pop(ctx);
                  onSaved();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: kPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  t('Save medicine', 'ඖෂධය සුරකින්න', 'மருந்தை சேமி'),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            if (existing != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: () async {
                    final confirmed = await showConfirmDialog(
                      ctx,
                      title: t(
                        'Delete ${existing.name}?',
                        '${existing.name} මකන්නද?',
                        '${existing.name} ஐ நீக்கவா?',
                        'Padam ${existing.name}?',
                      ),
                      message: t(
                        'This removes the medicine and its daily reminders.',
                        'මෙය ඖෂධය සහ එහි දිනපතා සිහිත්තම් ඉවත් කරයි.',
                        'இது மருந்தையும் அதன் தினசரி நினைவூட்டல்களையும் நீக்கும்.',
                      ),
                      confirmLabel: t('Delete', 'මකන්න', 'நீக்கு'),
                    );
                    if (!confirmed || !ctx.mounted) return;
                    Store.instance.meds.remove(existing);
                    Store.instance.saveMeds();
                    Notifications.instance.rescheduleAll();
                    Navigator.pop(ctx);
                    onSaved();
                  },
                  icon: Icon(Icons.delete_outline, color: kEmergency),
                  label: Text(
                    t('Delete medicine', 'ඖෂධය මකන්න', 'மருந்தை நீக்கு'),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: kEmergency,
                    ),
                  ),
                ),
              ),
            ],
          ],
      ),
    ),
  );
}
