import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'l10n.dart';
import 'store.dart';
import 'tts.dart';

// Design system: warm, calm, senior-friendly sizes.
// Minimum text 17px, minimum touch target 56px, high contrast.

/// Light/dark mode. Palette below is theme-aware; screens rebuild via notifier.
/// mode: 'system' (follow the phone), 'light', or 'dark'.
class ThemeKit extends ChangeNotifier {
  ThemeKit._() {
    // Re-evaluate when the OS switches between day & night appearance.
    WidgetsBinding.instance.platformDispatcher.onPlatformBrightnessChanged = () {
      if (mode == 'system') notifyListeners();
    };
  }
  static final ThemeKit instance = ThemeKit._();

  String mode = 'system';

  void setMode(String m) {
    if (mode == m) return;
    mode = m;
    notifyListeners();
  }

  /// Explicit override used by the quick header button.
  void setDark(bool d) => setMode(d ? 'dark' : 'light');

  bool get resolvedDark =>
      mode == 'dark' ||
      (mode == 'system' &&
          WidgetsBinding.instance.platformDispatcher.platformBrightness ==
              Brightness.dark);

  void toggle() => setMode(resolvedDark ? 'light' : 'dark');
}

// Brand colors — theme-aware getters (AAA contrast in both themes).
Color get kPrimary =>
    ThemeKit.instance.resolvedDark ? const Color(0xFF7CEFD9) : const Color(0xFF335C41); // sage / glowing teal
Color get kInfo =>
    ThemeKit.instance.resolvedDark ? const Color(0xFF7DD8E8) : const Color(0xFF1F5F58); // deep teal-navy
Color get kEmergency =>
    ThemeKit.instance.resolvedDark ? const Color(0xFFFFC94D) : const Color(0xFF93371F); // terracotta / glowing amber
Color get kWarning =>
    ThemeKit.instance.resolvedDark ? const Color(0xFFFFC94D) : const Color(0xFF6E530F); // amber
Color get kAubergine =>
    ThemeKit.instance.resolvedDark ? const Color(0xFFE2B8CC) : const Color(0xFF6B3A4E); // plum
Color get kCharcoal =>
    ThemeKit.instance.resolvedDark ? const Color(0xFF2A3230) : const Color(0xFF232931);

/// Foreground color to use on top of a filled accent (button text etc.).
Color get kOnAccent =>
    ThemeKit.instance.resolvedDark ? const Color(0xFF0E1412) : Colors.white;

// Neutrals (warm paper-white day / deep obsidian-charcoal night)
Color get kBg =>
    ThemeKit.instance.resolvedDark ? const Color(0xFF141917) : const Color(0xFFF6F3EC);
Color get kCard =>
    ThemeKit.instance.resolvedDark ? const Color(0xFF222B26) : Colors.white;

/// Page gradient endpoints + soft glows (prototype background recipe).
Color get kBgGradA =>
    ThemeKit.instance.resolvedDark ? const Color(0xFF0F1412) : const Color(0xFFEDE9DE);
Color get kBgGradB =>
    ThemeKit.instance.resolvedDark ? const Color(0xFF181F1B) : const Color(0xFFF6F3EC);
Color get kAccentSoft => ThemeKit.instance.resolvedDark
    ? const Color(0x1F7CEFD9)
    : const Color(0x1F335C41);
Color get kWarmSoft => ThemeKit.instance.resolvedDark
    ? const Color(0x1FFFC94D)
    : const Color(0x1A93371F);

/// Translucent card fill — the glass over the page gradient.
Color get kCardSoft => ThemeKit.instance.resolvedDark
    ? const Color(0xD9262F2A)
    : const Color(0xCCFFFFFF);
Color get kBorder =>
    ThemeKit.instance.resolvedDark ? const Color(0x2EF5F3EC) : const Color(0xFFE4E2DC);
Color get kText =>
    ThemeKit.instance.resolvedDark ? const Color(0xFFF5F3EC) : const Color(0xFF1C2320);
Color get kTextDim =>
    ThemeKit.instance.resolvedDark ? const Color(0xFFC7CFC6) : const Color(0xFF49544D);

// Tints (icon tiles, selected states)
Color tintOf(Color color) => Color.alphaBlend(color.withAlpha(24), kCard);

// Typeface switcher: three curated, ultra-legible families.
const kFontFamilies = <String, String>{
  'sans': 'Plus Jakarta Sans',
  'legible': 'Atkinson Hyperlegible',
  'serif': 'Lora',
};

String fontFamilyOf(String code) => kFontFamilies[code] ?? kFontFamilies['sans']!;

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
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: kText,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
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
      style: TextStyle(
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
  final Color? color;
  final String? speech;
  final bool showBack;

  const BigHeader({
    super.key,
    required this.title,
    this.color,
    this.speech,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? kPrimary;
    return Container(
      decoration: BoxDecoration(
        color: kCardSoft,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
        border: Border(bottom: BorderSide(color: kBorder)),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 10,
        left: 14,
        right: 18,
        bottom: 14,
      ),
      child: Row(
        children: [
          if (showBack)
            Material(
              color: tintOf(c),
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
                      Icon(Icons.arrow_back, color: c, size: 28),
                      const SizedBox(width: 6),
                      Text(
                        t('Back', 'ආපසු', 'பின்செல்'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: c,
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
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: kText,
                height: 1.2,
              ),
            ),
          ),
          if (speech != null)
            Material(
              color: tintOf(c),
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: () => Tts.instance.speakOrStop(speech!),
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child: Icon(
                    Icons.volume_up_rounded,
                    color: c,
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
  final Color? color;
  final Widget body;
  final String? speech;
  final bool showBack;

  const BigPage({
    super.key,
    required this.title,
    this.color,
    required this.body,
    this.speech,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(
        children: [
          // Prototype background: 160deg gradient + sage glow top-right +
          // warm glow bottom-left.
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-0.55, -1),
                  end: Alignment(0.55, 1),
                  colors: [kBgGradA, kBgGradB],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.85, -0.25),
                  radius: 1.1,
                  colors: [kAccentSoft, kAccentSoft.withAlpha(0)],
                  stops: const [0, 0.55],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.85, 0.95),
                  radius: 1.1,
                  colors: [kWarmSoft, kWarmSoft.withAlpha(0)],
                  stops: const [0, 0.5],
                ),
              ),
            ),
          ),
          Column(
            children: [
              BigHeader(
                title: title,
                color: color,
                speech: speech,
                showBack: showBack,
              ),
              Expanded(
                // Phone-first layout: on wide screens (web/desktop) keep content
                // a comfortable phone-like column instead of stretching edge to edge.
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: body,
                  ),
                ),
              ),
            ],
          ),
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
        color: backgroundColor ?? kCardSoft,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor ?? kBorder, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: ThemeKit.instance.resolvedDark
                ? const Color(0x66000000)
                : const Color(0x141C2320),
            blurRadius: 18,
            offset: const Offset(0, 6),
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
  Color? color,
}) {
  final c = color ?? kPrimary;
  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: kCard,
      title: Text(
        title,
        style: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w700,
          color: kText,
        ),
      ),
      content: Text(
        message,
        style: TextStyle(fontSize: 21, color: kText, height: 1.3),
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
              color: c,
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
  Color? confirmColor,
}) async {
  final cc = confirmColor ?? kEmergency;
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: kCard,
      title: Text(
        title,
        style: TextStyle(
          fontSize: 25,
          fontWeight: FontWeight.w700,
          color: kText,
        ),
      ),
      content: Text(
        message,
        style: TextStyle(fontSize: 21, color: kText, height: 1.3),
      ),
      actionsPadding: const EdgeInsets.all(12),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(
            t('Cancel', 'අවලංගු කරන්න', 'ரத்து செய்'),
            style: TextStyle(fontSize: 21, color: kTextDim),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            confirmLabel,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: cc,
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
