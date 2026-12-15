import 'package:flutter/material.dart';

import 'backup.dart';
import 'l10n.dart';
import 'notifications.dart';
import 'store.dart';
import 'ui.dart';
import 'widget_bridge.dart';

/// Settings: trip mode, backup, restore, and reminder times.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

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
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ContentCard(
            backgroundColor: store.paused ? tintOf(kWarning) : null,
            child: Column(
              children: [
                const Icon(Icons.flight_takeoff_rounded,
                    color: kWarning, size: 40),
                const SizedBox(height: 10),
                SwitchListTile(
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
                    style: const TextStyle(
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
                    style: const TextStyle(fontSize: 16, color: kTextDim),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ContentCard(
            child: Column(
              children: [
                const Icon(Icons.cloud_sync_rounded, color: kInfo, size: 40),
                const SizedBox(height: 10),
                Text(
                  t('Save or move your data', 'දත්ත සුරකින්න හෝ මාරු කරන්න', 'தரவை சேமிக்க அல்லது மாற்ற'),
                  style: const TextStyle(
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
                  style: const TextStyle(fontSize: 17, color: kTextDim),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _export(context),
                    icon: const Icon(Icons.upload_file, size: 28),
                    label: Text(t('Save backup file', 'උපතැති ගොනුව සුරකින්න', 'காப்பு கோப்பை சேமி')),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _restore(context),
                    icon: const Icon(Icons.download, size: 28, color: kInfo),
                    label: Text(
                      t('Restore from backup', 'උපතැති ගොනුවකින් පිළිගන්න', 'காப்புப்பிரதியிலிருந்து மீட்டமை'),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: kInfo,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: kInfo, width: 1.5),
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
