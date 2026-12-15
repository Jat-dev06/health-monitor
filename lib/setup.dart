import 'package:flutter/material.dart';

import 'l10n.dart';
import 'notifications.dart';
import 'store.dart';
import 'ui.dart';

class SetupPage extends StatefulWidget {
  final VoidCallback onFinished;

  const SetupPage({super.key, required this.onFinished});

  @override
  State<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<SetupPage> {
  final store = Store.instance;
  int _step = 0;

  late final TextEditingController _userNameCtrl;
  late final TextEditingController _helperNameCtrl;
  late final TextEditingController _helperPhoneCtrl;
  late final TextEditingController _serviceNumCtrl;
  late final TextEditingController _allergiesCtrl;
  late final TextEditingController _conditionsCtrl;
  late String _bloodType;

  @override
  void initState() {
    super.initState();
    _userNameCtrl = TextEditingController(text: store.userName);
    _helperNameCtrl = TextEditingController(text: store.emergencyName);
    _helperPhoneCtrl = TextEditingController(text: store.emergencyPhone);
    _serviceNumCtrl = TextEditingController(text: store.emergencyServiceNumber);
    _allergiesCtrl = TextEditingController(text: store.allergies);
    _conditionsCtrl = TextEditingController(text: store.conditions);
    _bloodType = store.bloodType;
  }

  @override
  void dispose() {
    _userNameCtrl.dispose();
    _helperNameCtrl.dispose();
    _helperPhoneCtrl.dispose();
    _serviceNumCtrl.dispose();
    _allergiesCtrl.dispose();
    _conditionsCtrl.dispose();
    super.dispose();
  }

  Future<void> _skipAll() async {
    tapFeedback();
    await store.saveSetupDone();
    widget.onFinished();
  }

  Future<void> _nextOrFinish() async {
    tapFeedback();
    if (_step == 1) {
      final hName = _helperNameCtrl.text.trim();
      final hPhone = _helperPhoneCtrl.text.trim();
      if ((hName.isEmpty) != (hPhone.isEmpty)) {
        await showBigDialog(
          context,
          title: t('Almost there', 'ටිකක් ඉතුරුයි', 'இன்னும் கொஞ்சம்'),
          message: t(
            'Please enter both your helper\'s name and phone number, or leave both empty.',
            'කරුණාකර උදවුකරුගේ නම සහ දුරකථන අංකය දෙකම ලියන්න, නැතිනම් දෙකම හිස්ව තබන්න.',
            'உதவியாளரின் பெயர் மற்றும் தொலைபேசி எண் இரண்டையும் உள்ளிடவும், அல்லது இரண்டையும் காலியாக விடவும்.',
          ),
          color: kEmergency,
        );
        return;
      }
      store.userName = _userNameCtrl.text.trim();
      await store.saveUserName();
      if (hName.isNotEmpty && hPhone.isNotEmpty) {
        store.emergencyName = hName;
        store.emergencyPhone = hPhone;
      }
      store.emergencyServiceNumber = _serviceNumCtrl.text.trim().isEmpty
          ? '911'
          : _serviceNumCtrl.text.trim();
      await store.saveEmergency();
    }

    if (_step < 2) {
      setState(() => _step++);
      return;
    }

    store.bloodType = _bloodType;
    store.allergies = _allergiesCtrl.text.trim();
    store.conditions = _conditionsCtrl.text.trim();
    await store.saveHealthCard();
    await store.saveSetupDone();
    widget.onFinished();
  }

  void _appendChip(TextEditingController ctrl, String value, {bool exclusive = false}) {
    setState(() {
      if (exclusive) {
        ctrl.text = value;
        return;
      }
      final current = ctrl.text.trim();
      if (current.isEmpty ||
          current.toLowerCase() == 'none' ||
          current == 'නැත' ||
          current == 'இல்லை') {
        ctrl.text = value;
      } else if (!current.split(',').map((s) => s.trim()).contains(value)) {
        ctrl.text = '$current, $value';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Column(
        children: [
          _SetupHeader(step: _step, onSkip: _skipAll),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (_step == 0) _buildLanguageAndSizeStep(),
                if (_step == 1) _buildPersonAndHelperStep(),
                if (_step == 2) _buildHealthCardStep(),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: kCard,
                border: Border(top: BorderSide(color: kBorder)),
              ),
              child: Row(
                children: [
                  if (_step > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          tapFeedback();
                          setState(() => _step--);
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          t('Back', 'ආපසු', 'பின்செல்'),
                          style: const TextStyle(fontSize: 21),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _nextOrFinish,
                      style: FilledButton.styleFrom(
                        backgroundColor: kPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        _step < 2
                            ? t('Next', 'ඊළඟ', 'அடுத்து')
                            : t('Finish setup', 'සූදානම්', 'முடி'),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageAndSizeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t(
            'Choose your language',
            'ඔබේ භාෂාව තෝරන්න',
            'உங்கள் மொழியைத் தேர்ந்தெடுக்கவும்',
          ),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (code, label) in [
              ('en', 'English'),
              ('ms', 'Bahasa Melayu'),
              ('si', 'සිංහල'),
              ('ta', 'தமிழ்'),
            ])
              ChoiceChip(
                label: Text(label, style: const TextStyle(fontSize: 20)),
                selected: Languages.instance.code == code,
                onSelected: (_) {
                  tapFeedback();
                  Languages.instance.set(code);
                  store.lang = code;
                  store.saveLang();
                  Notifications.instance.rescheduleAll();
                  Notifications.instance.rescheduleAppointmentReminders();
                },
                labelPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          t('Text size', 'අකුරු ප්‍රමාණය', 'எழுத்து அளவு'),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (scale, label) in [
              (1.0, t('Normal', 'සාමාන්‍ය', 'சாதாரணம்')),
              (1.15, t('Large', 'ලොකු', 'பெரிது')),
              (1.3, t('Extra large', 'බොහෝ ලොකු', 'மிகப் பெரிது')),
            ])
              ChoiceChip(
                label: Text(label, style: const TextStyle(fontSize: 20)),
                selected: Languages.instance.textScale == scale,
                onSelected: (_) {
                  tapFeedback();
                  Languages.instance.setTextScale(scale);
                  store.textScale = scale;
                  store.saveTextScale();
                },
                labelPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        ContentCard(
          borderColor: const Color(0xFFBFDCD5),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: tintOf(kPrimary),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.medication_rounded,
                  color: kPrimary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  t(
                    'Preview: Take 1 pill in the morning',
                    'පෙරදසුන: උදේ පෙති 1ක් ගන්න',
                    'முன்னோட்டம்: காலையில் 1 மாத்திரை எடுக்கவும்',
                  ),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: kText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPersonAndHelperStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t(
            'Your name & helper',
            'ඔබේ නම සහ උදවුකරු',
            'உங்கள் பெயர் & உதவியாளர்',
          ),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          t(
            'Optional — you can change this anytime.',
            'අවශ්‍ය නම් පමණි — ඕනෑම වේලාවක වෙනස් කළ හැක.',
            'விருப்பமானது — எப்போது வேண்டுமானாலும் மாற்றலாம்.',
          ),
          style: const TextStyle(fontSize: 17, color: kTextDim),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _userNameCtrl,
          style: const TextStyle(fontSize: 21),
          decoration: InputDecoration(
            labelText: t(
              'What should we call you? (optional)',
              'ඔබට කියන්නේ කුමන නමින්ද? (අවශ්‍ය නම්)',
              'உங்களை எப்படி அழைக்க வேண்டும்? (விருப்பம்)',
            ),
          ),
        ),
        const SizedBox(height: 22),
        ContentCard(
          borderColor: const Color(0xFFF0C0BD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.emergency_rounded, color: kEmergency, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      t(
                        'Who should "CALL FOR HELP" ring?',
                        '"උදව් අමතන්න" කාටද කතා කළ යුත්තේ?',
                        '"உதவிக்கு அழைக்க" யாரை அழைக்க வேண்டும்?',
                      ),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _helperNameCtrl,
                style: const TextStyle(fontSize: 21),
                decoration: InputDecoration(
                  labelText: t('Helper name', 'උදවුකරුගේ නම', 'உதவியாளர் பெயர்'),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _helperPhoneCtrl,
                style: const TextStyle(fontSize: 21),
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: t(
                    'Helper phone number',
                    'උදවුකරුගේ දුරකථන අංකය',
                    'உதவியாளர் தொலைபேசி எண்',
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _serviceNumCtrl,
                style: const TextStyle(fontSize: 21),
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: t(
                    'Emergency number (e.g. 911 / 1990)',
                    'හදිසි අංකය (උදා: 1990 / 119)',
                    'அவசர எண் (எ.கா: 1990 / 911)',
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHealthCardStep() {
    final noneLabel = t('None', 'නැත', 'இல்லை');
    final allergyChips = [
      (noneLabel, true),
      ('Penicillin', false),
      ('Sulfa', false),
    ];
    final conditionChips = [
      (t('High BP', 'අධි රුධිර පීඩනය', 'உயர் இரத்த அழுத்தம்'), false),
      (t('Diabetes', 'දියවැඩියාව', 'சர்க்கரை நோய்'), false),
      (t('Heart', 'හෘද රෝග', 'இதய நோய்'), false),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t(
            'My Health Card (optional)',
            'මගේ සෞඛ්‍ය කාඩ්පත (අවශ්‍ය නම්)',
            'என் உடல்நல அட்டை (விருப்பம்)',
          ),
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          t(
            'Helpful for doctors or in an emergency.',
            'වෛද්‍යවරුන්ට හෝ හදිසි අවස්ථාවකදී ප්‍රයෝජනවත් වේ.',
            'மருத்துவர்கள் அல்லது அவசர காலத்தில் உதவியாக இருக்கும்.',
          ),
          style: const TextStyle(fontSize: 17, color: kTextDim),
        ),
        const SizedBox(height: 18),
        Text(
          t('Blood type', 'රුධිර වර්ගය', 'இரத்த வகை'),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: Text(
                t('Not sure', 'දන්නේ නැත', 'தெரியாது'),
                style: const TextStyle(fontSize: 18),
              ),
              selected: _bloodType.isEmpty,
              onSelected: (_) => setState(() => _bloodType = ''),
            ),
            for (final bt in bloodTypes)
              ChoiceChip(
                label: Text(bt, style: const TextStyle(fontSize: 18)),
                selected: _bloodType == bt,
                onSelected: (sel) =>
                    setState(() => _bloodType = sel ? bt : ''),
              ),
          ],
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _allergiesCtrl,
          style: const TextStyle(fontSize: 21),
          decoration: InputDecoration(
            labelText: t(
              'Allergies (optional)',
              'අසාත්මිකතා (අවශ්‍ය නම්)',
              'ஒவ்வாமை (விருப்பம்)',
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (label, excl) in allergyChips)
              ActionChip(
                label: Text(label, style: const TextStyle(fontSize: 17)),
                onPressed: () =>
                    _appendChip(_allergiesCtrl, label, exclusive: excl),
              ),
          ],
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _conditionsCtrl,
          style: const TextStyle(fontSize: 21),
          decoration: InputDecoration(
            labelText: t(
              'Medical conditions (optional)',
              'රෝග තත්ත්ව (අවශ්‍ය නම්)',
              'உடல்நல நிலைகள் (விருப்பம்)',
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (label, excl) in conditionChips)
              ActionChip(
                label: Text(label, style: const TextStyle(fontSize: 17)),
                onPressed: () =>
                    _appendChip(_conditionsCtrl, label, exclusive: excl),
              ),
          ],
        ),
      ],
    );
  }
}

class _SetupHeader extends StatelessWidget {
  final int step;
  final VoidCallback onSkip;

  const _SetupHeader({required this.step, required this.onSkip});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: kPrimary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 14,
        left: 20,
        right: 16,
        bottom: 18,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  t(
                    'Welcome to My Health',
                    'My Health වෙත සාදරයෙන් පිළිගනිමු',
                    'My Health-க்கு வரவேற்கிறோம்',
                  ),
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: Colors.white.withAlpha(36),
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  onTap: onSkip,
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    child: Text(
                      t('Skip', 'මඟහරින්න', 'தவிர்'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            t(
              'Step ${step + 1} of 3',
              'පියවර ${step + 1} / 3',
              'படி ${step + 1} / 3',
            ),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Color(0xE6FFFFFF),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < 3; i++)
                Expanded(
                  child: Container(
                    height: 6,
                    margin: EdgeInsets.only(right: i < 2 ? 6 : 0),
                    decoration: BoxDecoration(
                      color: i <= step
                          ? Colors.white
                          : Colors.white.withAlpha(70),
                      borderRadius: BorderRadius.circular(4),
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
