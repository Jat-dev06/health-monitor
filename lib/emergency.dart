import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'l10n.dart';
import 'store.dart';
import 'ui.dart';

class EmergencyPage extends StatefulWidget {
  const EmergencyPage({super.key});

  @override
  State<EmergencyPage> createState() => _EmergencyPageState();
}

class _EmergencyPageState extends State<EmergencyPage> {
  final store = Store.instance;

  @override
  Widget build(BuildContext context) {
    final serviceNum = store.emergencyServiceNumber.trim().isEmpty
        ? '911'
        : store.emergencyServiceNumber.trim();

    return BigPage(
      title: t('Get Help', 'උදව් ලබන්න', 'உதவி பெற'),
      color: kCharcoal,
      speech: [
        t('In an emergency, stay calm and press the big red button.', 'හදිසි අවස්ථාවක සන්සුන් වන්න සහ ලොකු රතු බොත්තම ඔබන්න.', 'அவசர காலத்தில் அமைதியாக இருந்து பெரிய சிவப்பு பொத்தானை அழுத்துங்கள்.'),
        store.emergencyName.isEmpty
            ? t('No helper saved yet.', 'තවම උදවුකරු නැත.', 'இன்னும் உதவியாளர் இல்லை.')
            : t(
                'Your helper is ${store.emergencyName}, phone ${store.emergencyPhone}.',
                'ඔබේ උදවුකරු ${store.emergencyName}, දුරකථන ${store.emergencyPhone}.',
                'உங்கள் உதவியாளர் ${store.emergencyName}, தொலைபேசி ${store.emergencyPhone}.',
                'Penolong anda ialah ${store.emergencyName}, telefon ${store.emergencyPhone}.',
              ),
      ].join(' '),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Giant SOS button
          Container(
            width: double.infinity,
            height: 210,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x3DB3261E),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: FilledButton(
              onPressed: () {
                tapFeedback();
                _sos(context);
              },
              style: FilledButton.styleFrom(
                backgroundColor: kEmergency,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.emergency_rounded, size: 76, color: Colors.white),
                  const SizedBox(height: 8),
                  Text(
                    t('CALL FOR HELP', 'උදව් අමතන්න', 'உதவிக்கு அழைக்க'),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  if (store.emergencyName.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      store.emergencyName,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: Color(0xE6FFFFFF),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          _ContactCard(onChanged: () => setState(() {})),
          const SizedBox(height: 20),
          _HealthCard(onChanged: () => setState(() {})),
          const SizedBox(height: 20),
          ContentCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('In a real emergency:', 'හදිසි අවස්ථාවකදී:', 'உண்மையான அவசர காலத்தில்:'),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  t(
                    '1.  Stay calm.\n2.  Press the big red button.\n3.  If nobody answers, call $serviceNum.',
                    '1. සන්සුන් වන්න.\n2. රතු බොත්තම ඔබන්න.\n3. කවුරුත් නොපිළිතුරු දුන්නේ නම් $serviceNum අමතන්න.',
                    '1. அமைதியாக இருங்கள்.\n2. சிவப்பு பொத்தானை அழுத்துங்கள்.\n3. பதில் வரவில்லை என்றால் $serviceNum ஐ அழைக்கவும்.',
                  ),
                  style: const TextStyle(fontSize: 22, height: 1.6),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmAndCall(
                      context,
                      title: t(
                        'Call emergency ($serviceNum)?',
                        'හදිසි අංකය ($serviceNum) අමතන්නද?',
                        'அவசர எண் ($serviceNum) அழைக்கவா?',
                      ),
                      phone: serviceNum,
                    ),
                    icon: const Icon(Icons.local_hospital_rounded, size: 28, color: kEmergency),
                    label: Text(
                      t('Call $serviceNum', '$serviceNum අමතන්න', '$serviceNum ஐ அழை', 'Panggil $serviceNum'),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: kEmergency,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: kEmergency, width: 2),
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

  void _sos(BuildContext context) {
    final phone = store.emergencyPhone;
    if (phone.isEmpty) {
      showBigDialog(
        context,
        title: t('No helper saved yet', 'තවම උදවුකරු නැත', 'இன்னும் உதவியாளர் இல்லை'),
        message: t(
          'Ask a family member to save their phone number using "My helper" below.',
          '"මගේ උදවුකරු" භාවිතයෙන් දුරකථන අංකය සුරැකීමට පවුලේ අයගෙන් ඉල්ලන්න.',
          '"என் உதவியாளர்" பயன்படுத்தி தொலைபேசி எண்ணை சேமிக்க குடும்பத்தினரிடம் கேளுங்கள்.',
        ),
        color: kEmergency,
      );
      return;
    }
    _confirmAndCall(
      context,
      title: t(
        'Call ${store.emergencyName}?',
        '${store.emergencyName} ට කතා කරන්නද?',
        '${store.emergencyName} ஐ அழைக்கவா?',
        'Panggil ${store.emergencyName}?',
      ),
      phone: phone,
    );
  }

  Future<void> _confirmAndCall(
    BuildContext context, {
    required String title,
    required String phone,
  }) async {
    final confirmed = await showConfirmDialog(
      context,
      title: title,
      message: t(
        'Press CALL to ring $phone',
        'අමතන්න: $phone',
        'அழைக்க: $phone',
        'Tekan PANGGIL untuk menelefon $phone',
      ),
      confirmLabel: t('CALL', 'අමතන්න', 'அழை'),
      confirmColor: kEmergency,
    );
    if (!confirmed) return;
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}

class _ContactCard extends StatelessWidget {
  final VoidCallback onChanged;

  const _ContactCard({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    final hasContact = store.emergencyPhone.isNotEmpty;
    return ContentCard(
      borderColor: kEmergency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('My helper', 'මගේ උදවුකරු', 'என் உதவியாளர்'),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            hasContact
                ? '${store.emergencyName} - ${store.emergencyPhone}'
                : t('No helper saved yet.', 'තවම උදවුකරු සුරකින්නේ නැත.', 'இன்னும் உதவியாளர் சேமிக்கப்படவில்லை.'),
            style: const TextStyle(fontSize: 22),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _editContact(context),
              icon: Icon(
                hasContact ? Icons.edit : Icons.person_add,
                size: 30,
                color: kEmergency,
              ),
              label: Text(
                hasContact
                    ? t('Change helper', 'උදවුකරු වෙනස් කරන්න', 'உதவியாளரை மாற்று')
                    : t('Save my helper', 'උදවුකරු සුරකින්න', 'உதவியாளரை சேமி'),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: kEmergency,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: kEmergency, width: 2),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _editContact(BuildContext context) {
    final store = Store.instance;
    final nameCtrl = TextEditingController(text: store.emergencyName);
    final phoneCtrl = TextEditingController(text: store.emergencyPhone);
    final serviceCtrl = TextEditingController(text: store.emergencyServiceNumber);
    showBigSheet(
      context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            Text(
              t('My helper', 'මගේ උදවුකරු', 'என் உதவியாளர்'),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: nameCtrl,
              style: const TextStyle(fontSize: 22),
              decoration: InputDecoration(
                labelText: t('Helper name', 'උදවුකරුගේ නම', 'உதவியாளர் பெயர்'),
                labelStyle: const TextStyle(fontSize: 20),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneCtrl,
              style: const TextStyle(fontSize: 22),
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: t('Helper phone number', 'උදවුකරුගේ දුරකථන අංකය', 'உதவியாளர் தொலைபேசி எண்'),
                labelStyle: const TextStyle(fontSize: 20),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: serviceCtrl,
              style: const TextStyle(fontSize: 22),
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: t(
                  'Emergency number (e.g. 911 / 1990)',
                  'හදිසි අංකය (උදා: 1990 / 119)',
                  'அவசர எண் (எ.கா: 1990 / 911)',
                ),
                labelStyle: const TextStyle(fontSize: 19),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  if (nameCtrl.text.trim().isEmpty ||
                      phoneCtrl.text.trim().isEmpty) {
                    showBigDialog(
                      ctx,
                      title: t('Almost there', 'ටිකක් ඉතුරුයි', 'இன்னும் கொஞ்சம்'),
                      message: t(
                        'Please write a name and a phone number.',
                        'කරුණාකර නමක් සහ දුරකථන අංකයක් ලියන්න.',
                        'பெயர் மற்றும் தொலைபேசி எண்ணை எழுதவும்.',
                      ),
                      color: kEmergency,
                    );
                    return;
                  }
                  Store.instance.emergencyName = nameCtrl.text.trim();
                  Store.instance.emergencyPhone = phoneCtrl.text.trim();
                  Store.instance.emergencyServiceNumber =
                      serviceCtrl.text.trim().isEmpty
                      ? '911'
                      : serviceCtrl.text.trim();
                  Store.instance.saveEmergency();
                  Navigator.pop(ctx);
                  onChanged();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: kEmergency,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  t('Save helper', 'උදවුකරු සුරකින්න', 'உதவியாளரை சேமி'),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
      ),
    );
  }
}

class _HealthCard extends StatelessWidget {
  final VoidCallback onChanged;

  const _HealthCard({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    final hasInfo =
        store.bloodType.isNotEmpty ||
        store.allergies.isNotEmpty ||
        store.conditions.isNotEmpty ||
        store.meds.isNotEmpty;

    return ContentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.badge_rounded, color: kInfo, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  t('My Health Card', 'මගේ සෞඛ්‍ය කාඩ්පත', 'என் உடல்நல அட்டை'),
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (!hasInfo)
            Text(
              t(
                'Save blood type, allergies, or conditions to show a doctor or paramedic.',
                'වෛද්‍යවරයෙකුට පෙන්වීමට රුධිර වර්ගය, අසාත්මිකතා හෝ රෝග තත්ත්වයන් සුරකින්න.',
                'மருத்துவரிடம் காட்ட இரத்த வகை, ஒவ்வாமை அல்லது நோய்களை சேமிக்கவும்.',
              ),
              style: const TextStyle(fontSize: 18, color: kTextDim),
            )
          else ...[
            if (store.bloodType.isNotEmpty)
              _InfoLine(
                label: t('Blood type', 'රුධිර වර්ගය', 'இரத்த வகை'),
                value: store.bloodType,
              ),
            if (store.allergies.isNotEmpty)
              _InfoLine(
                label: t('Allergies', 'අසාත්මිකතා', 'ஒவ்வாமை'),
                value: store.allergies,
              ),
            if (store.conditions.isNotEmpty)
              _InfoLine(
                label: t('Conditions', 'රෝග තත්ත්ව', 'உடல்நல நிலை'),
                value: store.conditions,
              ),
            if (store.meds.isNotEmpty)
              _InfoLine(
                label: t('Medicines', 'ඖෂධ', 'மருந்துகள்'),
                value: store.meds.map((m) => '${m.name} (${m.dosage})').join(', '),
              ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _editHealthCard(context),
                  icon: const Icon(Icons.edit_outlined, size: 24, color: kInfo),
                  label: Text(
                    t('Edit info', 'වෙනස් කරන්න', 'திருத்து'),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: kInfo,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: kInfo, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              if (hasInfo) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _shareCard,
                    icon: const Icon(Icons.share, size: 24, color: kInfo),
                    label: Text(
                      t('Share', 'බෙදාගන්න', 'பகிர்'),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: kInfo,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: kInfo, width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _shareCard() {
    final store = Store.instance;
    final lines = <String>[
      t('My Health Card', 'මගේ සෞඛ්‍ය කාඩ්පත', 'என் உடல்நல அட்டை'),
      if (store.bloodType.isNotEmpty)
        '${t('Blood type', 'රුධිර වර්ගය', 'இரத்த வகை')}: ${store.bloodType}',
      if (store.allergies.isNotEmpty)
        '${t('Allergies', 'අසාත්මිකතා', 'ஒவ்வாமை')}: ${store.allergies}',
      if (store.conditions.isNotEmpty)
        '${t('Conditions', 'රෝග තත්ත්ව', 'உடல்நல நிலை')}: ${store.conditions}',
      if (store.meds.isNotEmpty)
        '${t('Medicines', 'ඖෂධ', 'மருந்துகள்')}: ${store.meds.map((m) => '${m.name} (${m.dosage})').join(', ')}',
      if (store.emergencyPhone.isNotEmpty)
        '${t('Helper', 'උදවුකරු', 'உதவியாளர்')}: ${store.emergencyName} - ${store.emergencyPhone}',
    ];
    SharePlus.instance.share(ShareParams(text: lines.join('\n')));
  }

  void _editHealthCard(BuildContext context) {
    final store = Store.instance;
    var selectedBlood = store.bloodType;
    final userNameCtrl = TextEditingController(text: store.userName);
    final allergiesCtrl = TextEditingController(text: store.allergies);
    final conditionsCtrl = TextEditingController(text: store.conditions);

    showBigSheet(
      context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('My Health Card', 'මගේ සෞඛ්‍ය කාඩ්පත', 'என் உடல்நல அட்டை'),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: userNameCtrl,
              style: const TextStyle(fontSize: 21),
              decoration: InputDecoration(
                labelText: t(
                  'Your name (optional)',
                  'ඔබේ නම (අවශ්‍ය නම්)',
                  'உங்கள் பெயர் (விருப்பம்)',
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              t('Blood type', 'රුධිර වර්ගය', 'இரத்த வகை'),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final bt in bloodTypes)
                  ChoiceChip(
                    label: Text(bt, style: const TextStyle(fontSize: 18)),
                    selected: selectedBlood == bt,
                    onSelected: (sel) =>
                        setSheet(() => selectedBlood = sel ? bt : ''),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: allergiesCtrl,
              style: const TextStyle(fontSize: 21),
              decoration: InputDecoration(
                labelText: t(
                  'Allergies (e.g. Penicillin, none)',
                  'අසාත්මිකතා (උදා: නැත)',
                  'ஒவ்வாமை (எ.கா: இல்லை)',
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: conditionsCtrl,
              style: const TextStyle(fontSize: 21),
              decoration: InputDecoration(
                labelText: t(
                  'Medical conditions (e.g. Diabetes)',
                  'රෝග තත්ත්ව (උදා: දියවැඩියාව)',
                  'உடல்நல நிலைகள் (எ.கா: சர்க்கரை நோய்)',
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  store.userName = userNameCtrl.text.trim();
                  store.bloodType = selectedBlood;
                  store.allergies = allergiesCtrl.text.trim();
                  store.conditions = conditionsCtrl.text.trim();
                  store.saveUserName();
                  store.saveHealthCard();
                  Navigator.pop(ctx);
                  onChanged();
                },
                style: FilledButton.styleFrom(backgroundColor: kInfo),
                child: Text(t('Save health card', 'සුරකින්න', 'சேமி')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final String label;
  final String value;

  const _InfoLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(fontSize: 19, color: kText),
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}
