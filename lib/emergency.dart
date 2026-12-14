import 'package:flutter/material.dart';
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
    return BigPage(
      title: t('Get Help', 'උදව් ලබන්න', 'உதவி பெற'),
      color: kRed,
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // Giant SOS button
          SizedBox(
            width: double.infinity,
            height: 220,
            child: FilledButton(
              onPressed: () => _sos(context),
              style: FilledButton.styleFrom(
                backgroundColor: kRed,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.emergency_rounded, size: 80, color: Colors.white),
                  const SizedBox(height: 8),
                  Text(
                    t('CALL FOR HELP', 'උදව් අමතන්න', 'உதவிக்கு அழைக்க'),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          _ContactCard(onChanged: () => setState(() {})),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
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
                    '1.  Stay calm.\n2.  Press the big red button.\n3.  If nobody answers, call 911.',
                    '1. සන්සුන් වන්න.\n2. රතු බොත්තම ඔබන්න.\n3. කවුරුත් නොපිළිතුරු දුන්නේ නම් 911 අමතන්න.',
                    '1. அமைதியாக இருங்கள்.\n2. சிவப்பு பொத்தானை அழுத்துங்கள்.\n3. பதில் வரவில்லை என்றால் 911 ஐ அழைக்கவும்.',
                  ),
                  style: const TextStyle(fontSize: 22, height: 1.6),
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
        color: kRed,
      );
      return;
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          t(
            'Call ${store.emergencyName}?',
            '${store.emergencyName} ට කතා කරන්නද?',
            '${store.emergencyName} ஐ அழைக்கவா?',
          ),
          style: const TextStyle(fontSize: 26),
        ),
        content: Text(
          t(
            'Press CALL to ring ${store.emergencyPhone}',
            'අමතන්න: ${store.emergencyPhone}',
            'அழைக்க: ${store.emergencyPhone}',
          ),
          style: const TextStyle(fontSize: 22),
        ),
        actionsPadding: const EdgeInsets.all(12),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              t('Not now', 'දැන් නැත', 'இப்போது இல்லை'),
              style: const TextStyle(fontSize: 22, color: Color(0xFF666666)),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final uri = Uri(scheme: 'tel', path: phone);
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri);
              }
            },
            child: Text(
              t('CALL', 'අමතන්න', 'அழை'),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: kRed,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  final VoidCallback onChanged;

  const _ContactCard({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final store = Store.instance;
    final hasContact = store.emergencyPhone.isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kRed, width: 2),
      ),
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
                color: kRed,
              ),
              label: Text(
                hasContact
                    ? t('Change helper', 'උදවුකරු වෙනස් කරන්න', 'உதவியாளரை மாற்று')
                    : t('Save my helper', 'උදවුකරු සුරකින්න', 'உதவியாளரை சேமி'),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: kRed,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: kRed, width: 2),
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
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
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
                      color: kRed,
                    );
                    return;
                  }
                  Store.instance.emergencyName = nameCtrl.text.trim();
                  Store.instance.emergencyPhone = phoneCtrl.text.trim();
                  Store.instance.saveEmergency();
                  Navigator.pop(ctx);
                  onChanged();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: kRed,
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
      ),
    );
  }
}
