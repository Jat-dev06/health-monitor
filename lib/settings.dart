import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'backup.dart';
import 'chat.dart';
import 'l10n.dart';
import 'notifications.dart';
import 'pickers.dart';
import 'sms.dart';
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

          // --- AI health assistant ---
          _AiCard(),
          const SizedBox(height: 16),

          // --- Care circle: SMS alerts via Twilio ---
          _SmsAlertCard(),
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

          // --- Version footer (pairs with the auto-update system) ---
          const SizedBox(height: 28),
          Center(
            child: FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snap) => Text(
                snap.hasData
                    ? 'My Health v${snap.data!.version}'
                    : 'My Health',
                style: TextStyle(fontSize: 14, color: kTextDim),
              ),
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

// --- Care circle: SMS alerts via Twilio, sent straight from the phone ---
class _SmsAlertCard extends StatefulWidget {
  @override
  State<_SmsAlertCard> createState() => _SmsAlertCardState();
}

class _SmsAlertCardState extends State<_SmsAlertCard> {
  late TextEditingController _sid;
  late TextEditingController _token;
  late TextEditingController _from;
  late TextEditingController _recipients;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final sms = SmsStore.instance;
    _sid = TextEditingController(text: sms.sid);
    _token = TextEditingController(text: sms.token);
    _from = TextEditingController(text: sms.from);
    _recipients = TextEditingController(text: sms.recipients.join(', '));
  }

  Future<void> _save({bool test = false}) async {
    final sms = SmsStore.instance;
    sms.sid = _sid.text.trim();
    sms.token = _token.text.trim();
    sms.from = _from.text.trim();
    sms.recipients = _recipients.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    await sms.save();
    if (!test) return;
    setState(() => _busy = true);
    final err = await sms.send(
      t(
        'My Health test message — SMS alerts are set up correctly.',
        'My Health පරීක්ෂණ පණිවිඩය — SMS දැනුම්දීම් නිවැරදිව සකසා ඇත.',
        'My Health சோதனை செய்தி — SMS அறிவிப்புகள் சரியாக அமைக்கப்பட்டுள்ளன.',
        'Ujian My Health — amaran SMS disediakan dengan betul.',
      ),
    );
    setState(() => _busy = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          err == null
              ? t('Test message sent!', 'පණිවිඩය යවන ලදී!', 'செய்தி அனுப்பப்பட்டது!')
              : t('Failed: $err', 'අසාර්ථකයි: $err', 'தோல்வி: $err'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sms = SmsStore.instance;
    return ContentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.family_restroom_rounded, color: kInfo, size: 34),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  t('Family SMS alerts', 'පවුලේ SMS දැනුම්දීම්', 'குடும்ப SMS அறிவிப்புகள்'),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: kText,
                  ),
                ),
              ),
              Switch(
                value: sms.enabled,
                onChanged: (v) async {
                  tapFeedback();
                  sms.enabled = v;
                  await sms.save();
                  setState(() {});
                },
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            t(
              'If a dose is missed, the family gets a text message. Needs a free Twilio account.',
              'මාත්\u200dරාවක් මඟහැරුණහොත් පවුලට SMS එකක් එවයි. Twilio නොමිලේ ගිණුමක් අවශ්‍යයි.',
              'டோஸ் தவறினால் குடும்பத்திற்கு SMS வரும். Twilio இலவச கணக்கு தேவை.',
              'Jika dos terlepas, keluarga menerima SMS. Perlukan akaun Twilio percuma.',
            ),
            style: TextStyle(fontSize: 15, color: kTextDim),
          ),
          if (sms.enabled) ...[
            const SizedBox(height: 12),
            _field(_sid, t('Twilio Account SID (AC…)', 'Twilio Account SID (AC…)', 'Twilio Account SID (AC…)')),
            const SizedBox(height: 10),
            _field(_token, t('Twilio Auth Token', 'Twilio Auth Token', 'Twilio Auth Token'), obscure: true),
            const SizedBox(height: 10),
            _field(_from, t('Twilio number (From)', 'Twilio අංකය (From)', 'Twilio எண் (From)')),
            const SizedBox(height: 10),
            _field(
              _recipients,
              t('Family numbers, comma separated', 'පවුලේ අංක, කොමාවකින් වෙන් කරන්න', 'குடும்ப எண்கள், காமாவால் பிரிக்கவும்'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _busy ? null : () => _save(test: true),
                    icon: Icon(Icons.send_rounded, size: 24),
                    label: Text(
                      t('Save & send test', 'සුරකින්න සහ පරීක්ෂාව', 'சேமி & சோதனை'),
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: kInfo,
                      foregroundColor: kOnAccent,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, String label, {bool obscure = false}) {
    return TextField(
      controller: c,
      obscureText: obscure,
      style: TextStyle(fontSize: 18, color: kText),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(fontSize: 15, color: kTextDim),
        filled: true,
        fillColor: kCard,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}


// --- AI health assistant: Gemini API key ---
class _AiCard extends StatefulWidget {
  @override
  State<_AiCard> createState() => _AiCardState();
}

class _AiCardState extends State<_AiCard> {
  late TextEditingController _key;

  @override
  void initState() {
    super.initState();
    _key = TextEditingController(text: AiStore.instance.apiKey);
  }

  @override
  Widget build(BuildContext context) {
    return ContentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.smart_toy_rounded, color: kInfo, size: 34),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  t('Health assistant (AI)', 'සෞඛ්‍ය සහායක (AI)', 'சுகாதார உதவியாளர் (AI)'),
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
              'Chat button on Today. Free key: aistudio.google.com → "Get API key".',
              'Today හි චැට් බොත්තම. නොමිලේ යතුර: aistudio.google.com → "Get API key".',
              'Today இல் அரட்டை பொத்தான். இலவச விசை: aistudio.google.com → "Get API key".',
              'Butang sembang di Today. Kunci percuma: aistudio.google.com → "Get API key".',
            ),
            style: TextStyle(fontSize: 15, color: kTextDim),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _key,
            obscureText: true,
            style: TextStyle(fontSize: 18, color: kText),
            decoration: InputDecoration(
              labelText: t('Google AI API key', 'Google AI API යතුර', 'Google AI API விசை'),
              labelStyle: TextStyle(fontSize: 15, color: kTextDim),
              filled: true,
              fillColor: kCard,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onSubmitted: (_) async {
              AiStore.instance.apiKey = _key.text.trim();
              await AiStore.instance.save();
            },
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                tapFeedback();
                AiStore.instance.apiKey = _key.text.trim();
                await AiStore.instance.save();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        t('Key saved.', 'යතුර සුරකින ලදී.', 'விசை சேமிக்கப்பட்டது.'),
                      ),
                    ),
                  );
                }
              },
              icon: Icon(Icons.save_rounded, size: 24),
              label: Text(
                t('Save key', 'යතුර සුරකින්න', 'விசையை சேமி'),
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: kInfo,
                foregroundColor: kOnAccent,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
