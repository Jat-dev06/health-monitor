import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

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
      title: 'Get Help',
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
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.emergency_rounded, size: 80, color: Colors.white),
                  SizedBox(height: 8),
                  Text(
                    'CALL FOR HELP',
                    style: TextStyle(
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
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'In a real emergency:',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 12),
                Text(
                  '1.  Stay calm.\n'
                  '2.  Press the big red button.\n'
                  '3.  If nobody answers, call 911.',
                  style: TextStyle(fontSize: 22, height: 1.6),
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
        title: 'No helper saved yet',
        message:
            'Ask a family member to save their phone number using "My helper" below.',
        color: kRed,
      );
      return;
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Call ${store.emergencyName}?',
            style: const TextStyle(fontSize: 26)),
        content: Text(
          'Press CALL to ring ${store.emergencyPhone}',
          style: const TextStyle(fontSize: 22),
        ),
        actionsPadding: const EdgeInsets.all(12),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Not now',
              style: TextStyle(fontSize: 22, color: Color(0xFF666666)),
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
            child: const Text(
              'CALL',
              style: TextStyle(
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
          const Text(
            'My helper',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            hasContact
                ? '${store.emergencyName} - ${store.emergencyPhone}'
                : 'No helper saved yet.',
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
                hasContact ? 'Change helper' : 'Save my helper',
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
            const Text(
              'My helper',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: nameCtrl,
              style: const TextStyle(fontSize: 22),
              decoration: const InputDecoration(
                labelText: 'Helper name',
                labelStyle: TextStyle(fontSize: 20),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneCtrl,
              style: const TextStyle(fontSize: 22),
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Helper phone number',
                labelStyle: TextStyle(fontSize: 20),
                border: OutlineInputBorder(),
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
                      title: 'Almost there',
                      message: 'Please write a name and a phone number.',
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
                child: const Text(
                  'Save helper',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
