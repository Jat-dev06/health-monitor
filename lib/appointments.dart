import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import 'l10n.dart';
import 'notifications.dart';
import 'store.dart';
import 'ui.dart';

class AppointmentsPage extends StatefulWidget {
  const AppointmentsPage({super.key});

  @override
  State<AppointmentsPage> createState() => _AppointmentsPageState();
}

class _AppointmentsPageState extends State<AppointmentsPage> {
  final store = Store.instance;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final upcoming = store.appointments
        .where((a) => a.at.isAfter(now.subtract(const Duration(hours: 2))))
        .toList();
    final past = store.appointments
        .where((a) => !a.at.isAfter(now.subtract(const Duration(hours: 2))))
        .toList();

    return BigPage(
      title: t('My Appointments', 'මගේ හමුවීම්', 'என் சந்திப்புகள்'),
      color: kAubergine,
      speech: [
        upcoming.isEmpty
            ? t('No upcoming appointments.', 'ඉදිරි හමුවීම් නැත.', 'வரும் சந்திப்புகள் இல்லை.')
            : t('You have ${upcoming.length} upcoming appointments.', 'ඉදිරි හමුවීම් ${upcoming.length} ක් ඇත.', 'வரும் சந்திப்புகள் ${upcoming.length} உள்ளன.'),
        for (final a in upcoming)
          '${a.doctor}, ${DateFormat('EEEE').format(a.at)} ${DateFormat('h:mm a').format(a.at)}${a.place.isEmpty ? '' : ', ${a.place}'}',
      ].join(' '),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (upcoming.isEmpty && past.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  const EmptyStateIcon(
                    icon: Icons.event_note_rounded,
                    color: kAubergine,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    t('No appointments yet', 'තවම හමුවීම් නැත', 'இன்னும் சந்திப்புகள் இல்லை'),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t(
                      'Add doctor visits here so you\nnever forget one.',
                      'වෛද්‍ය හමුවීම් මෙහි එකතු කරන්න\nඑකක්වත් අමතක නොවේ.',
                      'மருத்துவர் சந்திப்புகளை இங்கே\nசேர்க்கவும் - மறந்துவிடாதீர்கள்.',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 20, color: kTextDim),
                  ),
                ],
              ),
            )
          else ...[
            for (final a in upcoming)
              _ApptCard(
                appt: a,
                isPast: false,
                onTap: () => _openApptActions(a, isPast: false),
              ),
            if (upcoming.isNotEmpty) ...[
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _shareUpcoming(upcoming),
                  icon: const Icon(Icons.share, size: 26, color: kAubergine),
                  label: Text(
                    t('Send visits to family', 'හමුවීම් පවුලට යවන්න', 'சந்திப்புகளை குடும்பத்திற்கு அனுப்பு'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: kAubergine,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: kAubergine, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (past.isNotEmpty) ...[
              const SizedBox(height: 8),
              SectionLabel(
                text: t('Past visits', 'පැරණි හමුවීම්', 'கடந்த சந்திப்புகள்'),
              ),
              const SizedBox(height: 8),
              for (final a in past)
                _ApptCard(
                  appt: a,
                  isPast: true,
                  onTap: () => _openApptActions(a, isPast: true),
                ),
            ],
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _showEditSheet(context),
              icon: const Icon(Icons.add, size: 32),
              label: Text(
                t('Add an appointment', 'හමුවීමක් එකතු කරන්න', 'சந்திப்பு சேர்'),
              ),
              style: FilledButton.styleFrom(backgroundColor: kAubergine),
            ),
          ),
        ],
      ),
    );
  }

  void _shareUpcoming(List<Appointment> upcoming) {
    final lines = <String>[
      t('My upcoming doctor visits:', 'මගේ ඉදිරි වෛද්‍ය හමුවීම්:', 'என் வரவிருக்கும் மருத்துவர் சந்திப்புகள்:'),
      '',
      for (final a in upcoming)
        '• ${a.doctor}${a.place.isNotEmpty ? ' (${a.place})' : ''} — ${DateFormat('EEE, MMM d - h:mm a').format(a.at)}${a.note.isNotEmpty ? ' [${a.note}]' : ''}',
    ];
    SharePlus.instance.share(ShareParams(text: lines.join('\n')));
  }

  void _openApptActions(Appointment appt, {required bool isPast}) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          appt.doctor,
          style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w700),
        ),
        content: Text(
          '${appt.place.isEmpty ? '' : '${appt.place}\n'}${DateFormat('EEE, MMM d').format(appt.at)} - ${DateFormat('h:mm a').format(appt.at)}${appt.note.isEmpty ? '' : '\n\n${appt.note}'}',
          style: const TextStyle(fontSize: 21),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final confirmed = await showConfirmDialog(
                ctx,
                title: t('Delete this visit?', 'මෙම හමුවීම මකන්නද?', 'இந்த சந்திப்பை நீக்கவா?'),
                message: '${appt.doctor}\n${DateFormat('EEE, MMM d - h:mm a').format(appt.at)}',
                confirmLabel: t('Delete', 'මකන්න', 'நீக்கு'),
              );
              if (!confirmed || !ctx.mounted) return;
              Store.instance.appointments.remove(appt);
              await Store.instance.saveAppointments();
              await Notifications.instance.rescheduleAppointmentReminders();
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) setState(() {});
            },
            child: Text(
              t('Delete', 'මකන්න', 'நீக்கு'),
              style: const TextStyle(fontSize: 21, color: kEmergency),
            ),
          ),
          if (!isPast)
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _showEditSheet(context, appt);
              },
              child: Text(
                t('Edit', 'වෙනස් කරන්න', 'திருத்து'),
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: kAubergine,
                ),
              ),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              t('OK', 'හරි', 'சரி'),
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: kTextDim,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditSheet(BuildContext context, [Appointment? existing]) {
    final doctorCtrl = TextEditingController(text: existing?.doctor ?? '');
    final placeCtrl = TextEditingController(text: existing?.place ?? '');
    final noteCtrl = TextEditingController(text: existing?.note ?? '');
    var pickedDate = existing?.at ?? DateTime.now().add(const Duration(days: 1));
    var pickedTime = TimeOfDay.fromDateTime(
      existing?.at ?? DateTime(2026, 1, 1, 9, 0),
    );

    showBigSheet(
      context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
              Text(
                existing == null
                    ? t('Doctor visit', 'වෛද්‍ය හමුවීම', 'மருத்துவர் சந்திப்பு')
                    : t('Edit visit', 'හමුවීම වෙනස් කරන්න', 'சந்திப்பை திருத்து'),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: doctorCtrl,
                style: const TextStyle(fontSize: 22),
                decoration: InputDecoration(
                  labelText: t('Doctor name', 'වෛද්‍යවරයාගේ නම', 'மருத்துவர் பெயர்'),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: placeCtrl,
                style: const TextStyle(fontSize: 22),
                decoration: InputDecoration(
                  labelText: t('Where? (clinic, hospital)', 'කොහෙද? (සායනය, රෝහල)', 'எங்கே? (கிளினிக், மருத்துவமனை)'),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: ctx,
                          initialDate: pickedDate,
                          firstDate: DateTime.now().subtract(
                            const Duration(days: 365),
                          ),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365 * 3),
                          ),
                        );
                        if (d != null) setSheet(() => pickedDate = d);
                      },
                      icon: const Icon(Icons.calendar_month, size: 28),
                      label: Text(
                        DateFormat('EEE, MMM d').format(pickedDate),
                        style: const TextStyle(fontSize: 19),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final tm = await showTimePicker(
                          context: ctx,
                          initialTime: pickedTime,
                        );
                        if (tm != null) setSheet(() => pickedTime = tm);
                      },
                      icon: const Icon(Icons.schedule, size: 28),
                      label: Text(
                        pickedTime.format(ctx),
                        style: const TextStyle(fontSize: 19),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: noteCtrl,
                style: const TextStyle(fontSize: 22),
                decoration: InputDecoration(
                  labelText: t('What to bring? (optional)', 'ගෙන යන්න? (අවශ්‍ය නම්)', 'எடுத்துச் செல்ல? (விருப்பம்)'),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (doctorCtrl.text.trim().isEmpty) {
                      showBigDialog(
                        ctx,
                        title: t('Almost there', 'ටිකක් ඉතුරුයි', 'இன்னும் கொஞ்சம்'),
                        message: t(
                          'Please write the doctor name.',
                          'කරුණාකර වෛද්‍යවරයාගේ නම ලියන්න.',
                          'மருத்துவரின் பெயரை எழுதவும்.',
                        ),
                        color: kEmergency,
                      );
                      return;
                    }
                    final appt = Appointment(
                      doctor: doctorCtrl.text.trim(),
                      place: placeCtrl.text.trim(),
                      at: DateTime(
                        pickedDate.year,
                        pickedDate.month,
                        pickedDate.day,
                        pickedTime.hour,
                        pickedTime.minute,
                      ),
                      note: noteCtrl.text.trim(),
                    );
                    if (existing != null) {
                      Store.instance.appointments.remove(existing);
                    }
                    Store.instance.appointments.add(appt);
                    Store.instance.appointments.sort(
                      (a, b) => a.at.compareTo(b.at),
                    );
                    Store.instance.saveAppointments();
                    Notifications.instance.rescheduleAppointmentReminders();
                    Navigator.pop(ctx);
                    setState(() {});
                  },
                  style: FilledButton.styleFrom(backgroundColor: kAubergine),
                  child: Text(t('Save visit', 'සුරකින්න', 'சேமி')),
                ),
              ),
              if (existing != null) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () async {
                      final confirmed = await showConfirmDialog(
                        ctx,
                        title: t('Delete this visit?', 'මෙම හමුවීම මකන්නද?', 'இந்த சந்திப்பை நீக்கவா?'),
                        message: existing.doctor,
                        confirmLabel: t('Delete', 'මකන්න', 'நீக்கு'),
                      );
                      if (!confirmed || !ctx.mounted) return;
                      Store.instance.appointments.remove(existing);
                      Store.instance.saveAppointments();
                      Notifications.instance.rescheduleAppointmentReminders();
                      Navigator.pop(ctx);
                      setState(() {});
                    },
                    child: Text(
                      t('Delete this visit', 'මෙම හමුවීම මකන්න', 'இந்த சந்திப்பை நீக்கு'),
                      style: const TextStyle(
                        fontSize: 20,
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
}

class _ApptCard extends StatelessWidget {
  final Appointment appt;
  final bool isPast;
  final VoidCallback onTap;

  const _ApptCard({
    required this.appt,
    required this.isPast,
    required this.onTap,
  });

  String? _countdownLabel() {
    if (isPast) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(appt.at.year, appt.at.month, appt.at.day);
    final diff = day.difference(today).inDays;
    if (diff == 0) return t('Today', 'අද', 'இன்று');
    if (diff == 1) return t('Tomorrow', 'හෙට', 'நாளை');
    if (diff > 1 && diff <= 14) {
      return t('In $diff days', 'දින $diff කින්', '$diff நாட்களில்');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final color = isPast ? kTextDim : kAubergine;
    final countdown = _countdownLabel();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: ContentCard(
            borderColor: isPast ? kBorder : const Color(0xFFD9CBDF),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date badge (flexible height for large text scales)
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 64, minHeight: 64),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: tintOf(color),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat('MMM').format(appt.at).toUpperCase(),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                        Text(
                          '${appt.at.day}',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: color,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (countdown != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: tintOf(kAubergine),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              countdown,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: kAubergine,
                              ),
                            ),
                          ),
                        ),
                      Text(
                        appt.doctor,
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w700,
                          color: isPast ? kTextDim : kText,
                        ),
                      ),
                      const SizedBox(height: 3),
                      if (appt.place.isNotEmpty)
                        Text(
                          appt.place,
                          style: const TextStyle(fontSize: 19, color: kTextDim),
                        ),
                      Text(
                        DateFormat('h:mm a').format(appt.at),
                        style: TextStyle(fontSize: 19, color: color),
                      ),
                      if (appt.note.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            appt.note,
                            style: const TextStyle(
                              fontSize: 18,
                              color: kTextDim,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: 28, color: kTextDim),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
