import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'l10n.dart';
import 'store.dart';
import 'tts.dart';

// Design system: warm, calm, senior-friendly sizes.
// Minimum text 17px, minimum touch target 56px, high contrast.

// Brand colors
const kPrimary = Color(0xFF0F6B5C); // deep teal — medicines, general
const kInfo = Color(0xFF23527C); // deep navy — vitals & data
const kEmergency = Color(0xFFB3261E); // emergency red only
const kWarning = Color(0xFFB45309); // warm amber — due reminders / caution
const kAubergine = Color(0xFF6D4A7C); // muted plum — appointments
const kCharcoal = Color(0xFF232931); // calm dark header for Emergency screen

// Neutrals (warm paper-white palette to reduce glare)
const kBg = Color(0xFFF6F5F0);
const kCard = Color(0xFFFFFFFF);
const kBorder = Color(0xFFE4E2DC);
const kText = Color(0xFF1B1F24);
const kTextDim = Color(0xFF5A636E);

// Tints (icon tiles, selected states)
Color tintOf(Color color) => Color.alphaBlend(color.withAlpha(24), Colors.white);

String slotLabel(String slot) => switch (slot) {
  'Morning' => t('Morning', 'උදේ', 'காலை'),
  'Noon' => t('Noon', 'මධ්‍යහ්නය', 'மதியம்'),
  'Evening' => t('Evening', 'සවස', 'மாலை'),
  _ => t('Night', 'රාත්‍රි', 'இரவு'),
};

IconData slotIcon(String slot) => switch (slot) {
  'Morning' => Icons.wb_twilight_rounded,
  'Noon' => Icons.wb_sunny_rounded,
  'Evening' => Icons.brightness_4_rounded,
  _ => Icons.bedtime_rounded,
};

String slotTimeHint(String slot) {
  final hour = Store.instance.slotHours[slot] ?? defaultSlotHours[slot] ?? 8;
  final h12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
  final suffix = hour < 12 ? 'AM' : 'PM';
  return '$h12:00 $suffix';
}

String formatDateSafe(String pattern, DateTime dt) {
  final code = Languages.instance.code;
  try {
    return DateFormat(pattern, code).format(dt);
  } catch (_) {
    return DateFormat(pattern).format(dt);
  }
}

String currentDaySlot([DateTime? now]) {
  final h = (now ?? DateTime.now()).hour;
  if (h < 11) return 'Morning';
  if (h < 15) return 'Noon';
  if (h < 20) return 'Evening';
  return 'Night';
}

void tapFeedback() {
  HapticFeedback.lightImpact();
}

/// Primary action card for the home screen and vitals hub.
class BigCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? borderColor;

  const BigCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
    this.backgroundColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: backgroundColor ?? kCard,
        borderRadius: BorderRadius.circular(22),
        elevation: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: borderColor ?? kBorder, width: 1.2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: tintOf(color),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, size: 36, color: color),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: kText,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 17,
                          color: kTextDim,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 32,
                  color: borderColor != null ? color : kTextDim,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Layered circular badge for empty states.
class EmptyStateIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const EmptyStateIcon({super.key, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 112,
      decoration: BoxDecoration(
        color: tintOf(color),
        shape: BoxShape.circle,
        border: Border.all(color: color.withAlpha(45), width: 2),
      ),
      child: Icon(icon, size: 58, color: color),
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

/// Screen header with a clear, labeled Back pill button and optional read-aloud.
class BigHeader extends StatelessWidget {
  final String title;
  final Color color;
  final String? speech;

  const BigHeader({
    super.key,
    required this.title,
    this.color = kPrimary,
    this.speech,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 10,
        left: 14,
        right: 18,
        bottom: 18,
      ),
      child: Row(
        children: [
          Material(
            color: Colors.white.withAlpha(36),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                    const SizedBox(width: 6),
                    Text(
                      t('Back', 'ආපසු', 'பின்செல்'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.2,
              ),
            ),
          ),
          if (speech != null)
            Material(
              color: Colors.white.withAlpha(36),
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: () => Tts.instance.speakOrStop(speech!),
                borderRadius: BorderRadius.circular(14),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child: Icon(
                    Icons.volume_up_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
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
  final String? speech;

  const BigPage({
    super.key,
    required this.title,
    required this.color,
    required this.body,
    this.speech,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Column(
        children: [
          BigHeader(title: title, color: color, speech: speech),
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
  final Color? backgroundColor;

  const ContentCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? kCard,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor ?? kBorder, width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0B000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Consistent rounded bottom sheet with drag handle.
Future<T?> showBigSheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext ctx) builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: kCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 12,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: kBorder,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            builder(ctx),
          ],
        ),
      ),
    ),
  );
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
    builder: (ctx) => AlertDialog(
      backgroundColor: kCard,
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w700,
          color: kText,
        ),
      ),
      content: Text(
        message,
        style: const TextStyle(fontSize: 21, color: kText, height: 1.3),
      ),
      actionsPadding: const EdgeInsets.all(12),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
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

/// Senior-friendly two-button confirmation dialog.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  Color confirmColor = kEmergency,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: kCard,
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w700,
          color: kText,
        ),
      ),
      content: Text(
        message,
        style: const TextStyle(fontSize: 21, color: kText, height: 1.3),
      ),
      actionsPadding: const EdgeInsets.all(12),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(
            t('Cancel', 'අවලංගු කරන්න', 'ரத்து செய்'),
            style: const TextStyle(fontSize: 21, color: kTextDim),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            confirmLabel,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: confirmColor,
            ),
          ),
        ),
      ],
    ),
  );
  return result == true;
}

String formatWhen(DateTime at) {
  final now = DateTime.now();
  final sameDay = at.year == now.year && at.month == now.month && at.day == now.day;
  final time = formatDateSafe('h:mm a', at);
  if (sameDay) return '${t('Today', 'අද', 'இன்று')} $time';
  return '${formatDateSafe('MMM d', at)} $time';
}
