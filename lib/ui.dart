import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'l10n.dart';

// Design system: professional look, senior-friendly sizes.
// Minimum text 18px, minimum touch target 56px, high contrast.

// Brand colors
const kPrimary = Color(0xFF0F6B5C); // deep teal — medicines, general
const kInfo = Color(0xFF23527C); // deep navy — vitals & data
const kEmergency = Color(0xFFB3261E); // emergency red only
const kAubergine = Color(0xFF6D4A7C); // muted plum — appointments

// Neutrals
const kBg = Color(0xFFF5F6F8);
const kCard = Color(0xFFFFFFFF);
const kBorder = Color(0xFFE3E6EA);
const kText = Color(0xFF1B1F24);
const kTextDim = Color(0xFF5C6670);

// Tints (icon tiles, selected states)
Color tintOf(Color color) => Color.alphaBlend(color.withAlpha(24), Colors.white);

String slotLabel(String slot) => switch (slot) {
  'Morning' => t('Morning', 'උදේ', 'காலை'),
  'Noon' => t('Noon', 'මධ්‍යහ්නය', 'மதியம்'),
  'Evening' => t('Evening', 'සවස', 'மாலை'),
  _ => t('Night', 'රාත්‍රි', 'இரவு'),
};

/// Primary action card for the home screen.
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
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: kCard,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: kBorder),
            ),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: tintOf(color),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, size: 38, color: color),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          color: kText,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(fontSize: 17, color: kTextDim),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: 34, color: kTextDim),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small uppercase section label.
class SectionLabel extends StatelessWidget {
  final String text;

  const SectionLabel({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: kTextDim,
      ),
    );
  }
}

/// Screen header with a large back button.
class BigHeader extends StatelessWidget {
  final String title;
  final Color color;

  const BigHeader({super.key, required this.title, this.color = kPrimary});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color,
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 10,
        left: 8,
        right: 16,
        bottom: 16,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            iconSize: 38,
            tooltip: t('Back', 'ආපසු', 'பின்செல்'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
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

/// White content card used across screens.
class ContentCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? borderColor;

  const ContentCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor ?? kBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Large friendly dialog with one huge OK button.
Future<void> showBigDialog(
  BuildContext context, {
  required String title,
  required String message,
  Color color = kPrimary,
}) {
  return showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: kCard,
      title: Text(
        title,
        style: const TextStyle(fontSize: 25, color: kText),
      ),
      content: Text(message, style: const TextStyle(fontSize: 21, color: kText)),
      actionsPadding: const EdgeInsets.all(12),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            t('OK', 'හරි', 'சரி'),
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w700,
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
