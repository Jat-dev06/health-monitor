import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'l10n.dart';
import 'store.dart';
import 'ui.dart';

/// Last-7-days medicine adherence, one row per day.
class WeekPage extends StatelessWidget {
  const WeekPage({super.key});

  Color _ratioColor(double ratio) {
    if (ratio >= 0.8) return kPrimary;
    if (ratio >= 0.5) return kWarning;
    return kEmergency;
  }

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    final now = DateTime.now();

    // Today's live counts.
    var todayTaken = 0;
    var todayTotal = 0;
    for (final med in store.meds) {
      for (final slot in med.times) {
        todayTotal++;
        if (med.takenToday[slot] == true) todayTaken++;
      }
    }

    final rows = <(DateTime, int, int)>[
      (now, todayTaken, todayTotal),
      for (var d = 1; d <= 6; d++)
        () {
          final key = dateKey(now.subtract(Duration(days: d)));
          final rec = store.history[key];
          return (
            now.subtract(Duration(days: d)),
            rec?['taken'] ?? 0,
            rec?['total'] ?? 0,
          );
        }(),
    ];

    final weekTaken = rows.fold<int>(0, (s, r) => s + r.$2);
    final weekTotal = rows.fold<int>(0, (s, r) => s + r.$3);

    return BigPage(
      title: t('This week', 'මෙම සතිය', 'இந்த வாரம்'),
      color: kPrimary,
      speech: [
        weekTotal == 0
            ? t('No doses scheduled yet.', 'මාත්‍රා තවම නැත.', 'இன்னும் மாத்திரைகள் இல்லை.')
            : t(
                '$weekTaken of $weekTotal doses taken this week.',
                'இந்த வாரம் $weekTotal இல் $weekTaken எடுக்கப்பட்டது.',
                'இந்த வாரம் $weekTotal இல் $weekTaken எடுத்தப்பட்டது.',
              ),
      ].join(' '),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ContentCard(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Icon(Icons.insights_rounded, color: kPrimary, size: 34),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    weekTotal == 0
                        ? t('No doses scheduled yet', 'මාත්‍රා තවම නැත', 'இன்னும் மாத்திரைகள் இல்லை')
                        : t(
                            '$weekTaken of $weekTotal doses taken this week',
                            'இந்த வாரம் $weekTotal இல் $weekTaken எடுக்கப்பட்டது',
                            'இந்த வாரம் $weekTotal இல் $weekTaken எடுத்தப்பட்டது',
                          ),
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: kText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          for (final (day, taken, total) in rows) ...[
            _DayRow(
              day: day,
              taken: taken,
              total: total,
              isToday: day.day == now.day,
              color: _ratioColor(total == 0 ? 1.0 : taken / total),
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  final DateTime day;
  final int taken;
  final int total;
  final bool isToday;
  final Color color;

  const _DayRow({
    required this.day,
    required this.taken,
    required this.total,
    required this.isToday,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dayDiff = DateTime(now.year, now.month, now.day)
        .difference(DateTime(day.year, day.month, day.day))
        .inDays;
    final label = switch (dayDiff) {
      0 => t('Today', 'අද', 'இன்று'),
      1 => t('Yesterday', 'ඊයේ', 'நேற்று'),
      _ => DateFormat('EEEE').format(day),
    };
    final ratio = total == 0 ? 0.0 : (taken / total).clamp(0.0, 1.0);

    return ContentCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderColor: isToday ? kPrimary : null,
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: total == 0 ? kBorder : color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 14),
          SizedBox(
            width: 110,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: isToday ? kPrimary : kText,
                  ),
                ),
                Text(
                  DateFormat('MMM d').format(day),
                  style: const TextStyle(fontSize: 15, color: kTextDim),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  total == 0
                      ? t('No medicines', 'ඖෂධ නැත', 'மருந்துகள் இல்லை')
                      : '$taken / $total',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: total == 0 ? kTextDim : color,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 6,
                    backgroundColor: kBg,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      total == 0 ? kBorder : color,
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
