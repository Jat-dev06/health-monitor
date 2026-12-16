import 'package:flutter/material.dart';

import 'backup.dart';
import 'l10n.dart';
import 'notifications.dart';
import 'pickers.dart';
import 'store.dart';
import 'ui.dart';
import 'widget_bridge.dart';

/// Settings: trip mode, backup, restore, and reminder times.
class SettingsPage extends StatefulWidget {
  final bool showBack;
  const SettingsPage({super.key, this.showBack = true});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    return BigPage(
      title: t('Settings', 'සැකසුම්', 'அமைப்புகள்'),
      color: kInfo,
      showBack: widget.showBack,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ContentCard(
            backgroundColor: store.paused ? tintOf(kWarning) : null,
            child: Column(
              children: [
                Icon(Icons.flight_takeoff_rounded,
                    color: kWarning, size: 40),
                const SizedBox(height: 10),
                Material(
                  type: MaterialType.transparency,
                  child: SwitchListTile(
                  value: store.paused,
                  onChanged: (v) async {
                    tapFeedback();
                    setState(() => store.paused = v);
                    await store.savePaused();
                    await Notifications.instance.rescheduleAll();
                    await Notifications.instance
                        .rescheduleAppointmentReminders();
                    await WidgetBridge.pushNextDose();
                  },
                  activeThumbColor: kWarning,
                  title: Text(
                    t('Trip mode', 'සංචාර මාදිලිය', 'பயண முறை'),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: kText,
                    ),
                  ),
                  subtitle: Text(
                    t(
                      'Pause all reminders — for travel or a hospital stay.',
                      'සියලු සිහිත්තම් නවත්වන්න — ගමනකදී හෝ රෝහලේදී.',
                      'எல்லா நினைவூட்டல்களையும் நிறுத்து — பயணம் அல்லது மருத்துவமனை தங்கியிருக்கும் போது.',
                    ),
                    style: TextStyle(fontSize: 16, color: kTextDim),
                  ),
                ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // --- Appearance: dark mode (auto / light / dark) ---
          ContentCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      ThemeKit.instance.resolvedDark
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      color: kPrimary,
                      size: 34,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        t('Dark mode', 'අඳුරු පෙනුම', 'இருள் பார்வை'),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: kText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  t(
                    'Follow the phone, or pick one.',
                    'දුරකථනය අනුව, නැතිනම් එකක් තෝරන්න.',
                    'தொலைபேசியைப் பின்பற்றவும், அல்லது ஒன்றைத் தேர்வுசெய்யவும்.',
                  ),
                  style: TextStyle(fontSize: 16, color: kTextDim),
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: 'system',
                      icon: Icon(Icons.brightness_auto_rounded, size: 26),
                      label: Text(
                        t('Auto', 'ස්වයං', 'தானாக'),
                        style: TextStyle(fontSize: 17),
                      ),
                    ),
                    ButtonSegment(
                      value: 'light',
                      icon: Icon(Icons.light_mode_rounded, size: 26),
                      label: Text(
                        t('Light', 'දිවයි', 'பகல்'),
                        style: TextStyle(fontSize: 17),
                      ),
                    ),
                    ButtonSegment(
                      value: 'dark',
                      icon: Icon(Icons.dark_mode_rounded, size: 26),
                      label: Text(
                        t('Dark', 'රාත්‍රි', 'இரவு'),
                        style: TextStyle(fontSize: 17),
                      ),
                    ),
                  ],
                  selected: {ThemeKit.instance.mode},
                  onSelectionChanged: (sel) {
                    tapFeedback();
                    setState(() => ThemeKit.instance.setMode(sel.first));
                    Store.instance.saveThemeMode();
                  },
                  style: ButtonStyle(
                    visualDensity: VisualDensity.comfortable,
                    side: WidgetStatePropertyAll(BorderSide(color: kBorder)),
                    backgroundColor: WidgetStateProperty.resolveWith((states) =>
                        states.contains(WidgetState.selected)
                            ? kPrimary
                            : Colors.transparent),
                    foregroundColor: WidgetStateProperty.resolveWith((states) =>
                        states.contains(WidgetState.selected)
                            ? kOnAccent
                            : kTextDim),
                  ),
                ),
                if (ThemeKit.instance.mode == 'system') ...[
                  const SizedBox(height: 8),
                  Text(
                    t(
                      "Auto: follows your phone's day & night setting.",
                      'ස්වයං: ඔබේ දුරකථනයේ දින සහ රාත්‍රි සැකසුම අනුව.',
                      'தானாக: உங்கள் தொலைபேசியின் பகல்-இரவு அமைப்பைப் பின்பற்றுகிறது.',
                    ),
                    style: TextStyle(fontSize: 15, color: kTextDim),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // --- Appearance: typeface ---
          ContentCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.font_download_rounded, color: kPrimary, size: 34),
                const SizedBox(height: 8),
                Text(
                  t('Typeface', 'අකුරු විලාසය', 'எழுத்துரு'),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: kText,
                  ),
                ),
                Text(
                  t(
                    'Three ways to read — pick your favourite.',
                    'කියවීමට ක්රම තුනක් — ඔබේ ප්‍රියතමය තෝරන්න.',
                    'வாசிப்பதற்கு மூன்று வழிகள் — உங்களுக்கு பிடித்ததை தேர்வு செய்யுங்கள்.',
                  ),
                  style: TextStyle(fontSize: 16, color: kTextDim),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final (code, label, previewFont) in [
                      ('sans', 'Modern Sans', 'Plus Jakarta Sans'),
                      ('legible', 'High legibility', 'Atkinson Hyperlegible'),
                      ('serif', 'Warm Serif', 'Lora'),
                    ])
                      ChoiceChip(
                        label: Text(
                          label,
                          style: TextStyle(
                            fontSize: 19,
                            fontFamily: previewFont,
                          ),
                        ),
                        selected: store.fontFamily == code,
                        onSelected: (_) {
                          tapFeedback();
                          setState(() => store.fontFamily = code);
                          store.saveFontFamily();
                        },
                        labelPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // --- Appearance: text size ---
          ContentCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.format_size, color: kPrimary, size: 34),
                const SizedBox(height: 8),
                Text(
                  t('Text size', 'අකුරු ප්‍රමාණය', 'எழுத்து அளவு'),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: kText,
                  ),
                ),
                Text(
                  t(
                    'The whole app grows with your choice.',
                    'ඔබේ තේරීමට අනුව යෙදුම ම විශාල වේ.',
                    'உங்கள் தேர்வுக்கு ஏற்ப பயன்பாடு முழுவதும் பெரிதாகும்.',
                  ),
                  style: TextStyle(fontSize: 16, color: kTextDim),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final (scale, label) in [
                      (1.0, t('Standard', 'සාමාන්‍ය', 'சாதாரணம்')),
                      (1.125, t('Large', 'ලොකු', 'பெரிது')),
                      (1.25, t('Extra large', 'බොහෝ ලොකු', 'மிகப் பெரிது')),
                      (1.4, t('Maximum', 'උපරිම', 'அதிகபட்சம்')),
                    ])
                      ChoiceChip(
                        label: Text(label, style: TextStyle(fontSize: 19)),
                        selected: Languages.instance.textScale == scale,
                        onSelected: (_) {
                          tapFeedback();
                          setState(() {
                            Languages.instance.setTextScale(scale);
                            store.textScale = scale;
                          });
                          store.saveTextScale();
                        },
                        labelPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // --- Language ---
          ContentCard(
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => pickLanguage(context),
                icon: Icon(Icons.language, size: 28, color: kPrimary),
                label: Text(
                  t('Language', 'භාෂාව', 'மொழி'),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: kPrimary,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: kBorder, width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ContentCard(
            child: Column(
              children: [
                Icon(Icons.cloud_sync_rounded, color: kInfo, size: 40),
                const SizedBox(height: 10),
                Text(
                  t('Save or move your data', 'දත්ත සුරකින්න හෝ මාරු කරන්න', 'தரவை சேமிக்க அல்லது மாற்ற'),
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: kText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  t(
                    'Medicines, readings, appointments\nand history are saved in one file.',
                    'ඖෂධ, කියවීම්, හමුවීම් සහ ඉතිහාසය\nඑක් ගොනුවක සුරකියයි.',
                    'மருந்துகள், அளவீடுகள், சந்திப்புகள்,\nவரலாறு எல்லாம் ஒரு கோப்பில் சேமிக்கப்படும்.',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17, color: kTextDim),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _export(context),
                    icon: Icon(Icons.upload_file, size: 28),
                    label: Text(t('Save backup file', 'උපතැති ගොනුව සුරකින්න', 'காப்பு கோப்பை சேமி')),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _restore(context),
                    icon: Icon(Icons.download, size: 28, color: kInfo),
                    label: Text(
                      t('Restore from backup', 'උපතැති ගොනුවකින් පිළිගන්න', 'காப்புப்பிரதியிலிருந்து மீட்டமை'),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: kInfo,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: kInfo, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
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

  Future<void> _export(BuildContext context) async {
    final json = await Backup.exportAndShare(Store.instance);
    if (context.mounted && json != null) {
      showBigDialog(
        context,
        title: t('Backup ready', 'උපතැති ගොනුව සූදානම්', 'காப்பு தயார்'),
        message: t(
          'Send it to yourself on WhatsApp or save to Files. On a new phone, use "Restore from backup".',
          'WhatsApp හි ඔබටම යවන්න හෝ Files හි සුරකින්න. අලුත් දුරකථනයක "උපතැති ගොනුවකින් පිළිගන්න" භාවිතා කරන්න.',
          'WhatsApp இல் உங்களுக்கே அனுப்பவும் அல்லது Files இல் சேமிக்கவும். புதிய கைபேசியில் "காப்புப்பிரதியிலிருந்து மீட்டமை" பயன்படுத்தவும்.',
        ),
        color: kInfo,
      );
    }
  }

  Future<void> _restore(BuildContext context) async {
    final result = await Backup.pickAndRestore(Store.instance);
    if (!context.mounted || result == null) return;
    if (result) {
      await Notifications.instance.rescheduleAll();
      await Notifications.instance.rescheduleAppointmentReminders();
      if (context.mounted) {
        showBigDialog(
          context,
          title: t('Restored!', 'පිළිගත්තා!', 'மீட்டமைக்கப்பட்டது!'),
          message: t(
            'Your data is back. Everything is up to date.',
            'ඔබේ දත්ත ආපසු ලැබුණි. සියල්ල යාවත්කාලීනයි.',
            'உங்கள் தரவு திரும்பியது. எல்லாம் புதுப்பிக்கப்பட்டது.',
          ),
          color: kPrimary,
        );
      }
    } else {
      showBigDialog(
        context,
        title: t('Could not restore', 'පිළිගත නොහැක', 'மீட்டமைக்க முடியவில்லை'),
        message: t(
          'That file is not a My Health backup.',
          'එම ගොනුව My Health උපතැති ගොනුවක් නොවේ.',
          'அந்த கோப்பு My Health காப்புப்பிரதி அல்ல.',
        ),
        color: kEmergency,
      );
    }
  }
}
