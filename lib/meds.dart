import 'package:flutter/material.dart';

import 'store.dart';
import 'ui.dart';

class MedsPage extends StatefulWidget {
  const MedsPage({super.key});

  @override
  State<MedsPage> createState() => _MedsPageState();
}

class _MedsPageState extends State<MedsPage> {
  final store = Store.instance;

  @override
  Widget build(BuildContext context) {
    return BigPage(
      title: 'My Medicines',
      color: kGreen,
      body: store.meds.isEmpty
          ? const EmptyMeds()
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                for (final med in store.meds)
                  MedCard(
                    med: med,
                    onChanged: () => setState(() {}),
                  ),
                const SizedBox(height: 12),
                _AddMedButton(onAdded: () => setState(() {})),
              ],
            ),
    );
  }
}

class EmptyMeds extends StatelessWidget {
  const EmptyMeds({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.medication_rounded, size: 90, color: kGreen),
            const SizedBox(height: 20),
            const Text(
              'No medicines yet',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Ask a family member to add\nyour medicines here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, color: Color(0xFF666666)),
            ),
            const SizedBox(height: 30),
            _AddMedButton(onAdded: () {}),
          ],
        ),
      ),
    );
  }
}

class MedCard extends StatelessWidget {
  final Medication med;
  final VoidCallback onChanged;

  const MedCard({super.key, required this.med, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            med.name,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            med.dosage,
            style: const TextStyle(fontSize: 20, color: Color(0xFF666666)),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final slot in med.times)
                _SlotButton(med: med, slot: slot, onChanged: onChanged),
            ],
          ),
        ],
      ),
    );
  }
}

class _SlotButton extends StatelessWidget {
  final Medication med;
  final String slot;
  final VoidCallback onChanged;

  const _SlotButton({
    required this.med,
    required this.slot,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final taken = med.takenToday[slot] == true;
    return OutlinedButton.icon(
      onPressed: () {
        med.takenToday[slot] = !taken;
        Store.instance.saveMeds();
        onChanged();
      },
      icon: Icon(
        taken ? Icons.check_circle : Icons.circle_outlined,
        size: 30,
        color: taken ? kGreen : Colors.grey,
      ),
      label: Text(
        slot,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: taken ? kGreen : const Color(0xFF444444),
        ),
      ),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: taken ? kGreen : Colors.grey, width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}

class _AddMedButton extends StatelessWidget {
  final VoidCallback onAdded;

  const _AddMedButton({required this.onAdded});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: () => _showAddDialog(context),
        icon: const Icon(Icons.add, size: 32),
        label: const Text(
          'Add a medicine',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: kGreen,
          padding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final doseCtrl = TextEditingController();
    final selected = <String>{};

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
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
                'New medicine',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: nameCtrl,
                style: const TextStyle(fontSize: 22),
                decoration: InputDecoration(
                  labelText: 'Medicine name',
                  labelStyle: const TextStyle(fontSize: 20),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.mic_none, size: 30),
                    onPressed: () {}, // placeholder for voice input
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: doseCtrl,
                style: const TextStyle(fontSize: 22),
                decoration: const InputDecoration(
                  labelText: 'How much? (e.g. 1 pill)',
                  labelStyle: TextStyle(fontSize: 20),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'When to take it?',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final slot in daySlots)
                    FilterChip(
                      label: Text(
                        slot,
                        style: const TextStyle(fontSize: 20),
                      ),
                      selected: selected.contains(slot),
                      onSelected: (v) =>
                          setSheet(() => v ? selected.add(slot) : selected.remove(slot)),
                      labelPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty || selected.isEmpty) {
                      showBigDialog(
                        ctx,
                        title: 'Almost there',
                        message:
                            'Please write the medicine name and pick at least one time of day.',
                        color: kRed,
                      );
                      return;
                    }
                    Store.instance.meds.add(
                      Medication(
                        name: nameCtrl.text.trim(),
                        dosage: doseCtrl.text.trim().isEmpty
                            ? 'As directed'
                            : doseCtrl.text.trim(),
                        times: selected.toList(),
                      ),
                    );
                    Store.instance.saveMeds();
                    Navigator.pop(ctx);
                    onAdded();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: kGreen,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Save medicine',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
