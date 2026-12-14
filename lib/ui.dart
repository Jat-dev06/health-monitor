import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'l10n.dart';

// Shared senior-friendly building blocks: big text, big targets, high contrast.

const kGreen = Color(0xFF1B7A3D);
const kBlue = Color(0xFF1565C0);
const kRed = Color(0xFFC62828);
const kBg = Color(0xFFF4F1EA);

String slotLabel(String slot) => switch (slot) {
  'Morning' => t('Morning', 'උදේ', 'காலை'),
  'Noon' => t('Noon', 'මධ්‍යහ්නය', 'மதியம்'),
  'Evening' => t('Evening', 'සවස', 'மாலை'),
  _ => t('Night', 'රාත්‍රි', 'இரவு'),
};

/// Big full-width card button used on the home screen.
class BigCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const BigCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Icon(icon, size: 56, color: Colors.white),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: 40, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Screen header with a huge back button.
class BigHeader extends StatelessWidget {
  final String title;
  final Color color;

  const BigHeader({super.key, required this.title, this.color = kGreen});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color,
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 8,
        left: 8,
        right: 16,
        bottom: 16,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            iconSize: 40,
            tooltip: t('Back', 'ආපසු', 'பின்செல்'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Simple page scaffold for sub-screens.
class BigPage extends StatelessWidget {
  final String title;
  final Color color;
  final Widget body;

  const BigPage({
    super.key,
    required this.title,
    required this.color,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Column(
        children: [
          BigHeader(title: title, color: color),
          Expanded(child: body),
        ],
      ),
    );
  }
}

/// Large friendly dialog with one huge OK button.
Future<void> showBigDialog(
  BuildContext context, {
  required String title,
  required String message,
  Color color = kGreen,
}) {
  return showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(title, style: const TextStyle(fontSize: 26)),
      content: Text(message, style: const TextStyle(fontSize: 22)),
      actionsPadding: const EdgeInsets.all(12),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            t('OK', 'හරි', 'சரி'),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}

String formatWhen(DateTime at) {
  final now = DateTime.now();
  final sameDay = at.year == now.year && at.month == now.month && at.day == now.day;
  final time = DateFormat('h:mm a').format(at);
  if (sameDay) return '${t('Today', 'අද', 'இன்று')} $time';
  return '${DateFormat('MMM d').format(at)} $time';
}
