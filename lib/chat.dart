import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n.dart';
import 'store.dart';
import 'vitals.dart';
import 'ui.dart';

/// Settings for the built-in AI health assistant (Gemini API key).
class AiStore extends ChangeNotifier {
  AiStore._();
  static final AiStore instance = AiStore._();

  String apiKey = '';

  Future<void> load() async {
    final sp = await SharedPreferences.getInstance();
    apiKey = sp.getString('aiApiKey') ?? '';
  }

  Future<void> save() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString('aiApiKey', apiKey);
    notifyListeners();
  }
}

class _ChatMsg {
  final bool fromUser;
  final String text;
  _ChatMsg(this.fromUser, this.text);
}

/// Simple, senior-friendly AI chat. Knows today's meds/vitals context,
/// answers in the app's language, and never replaces a doctor.
class ChatPage extends StatefulWidget {
  final bool showBack;
  const ChatPage({super.key, this.showBack = true});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final _messages = <_ChatMsg>[];
  bool _waiting = false;

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String _buildContext() {
    final store = Store.instance;
    final now = DateTime.now();
    final b = StringBuffer();
    final langName = switch (Languages.instance.code) {
      'si' => 'Sinhala',
      'ta' => 'Tamil',
      'ms' => 'Malay (Bahasa Melayu)',
      _ => 'English',
    };
    b.writeln(
      'Date: ${DateFormat('EEEE, d MMMM yyyy').format(now)}. '
      'Reply in $langName.',
    );
    if (store.userName.trim().isNotEmpty) {
      b.writeln('User name: ${store.userName.trim()}.');
    }
    if (store.meds.isNotEmpty) {
      b.writeln('Medicines:');
      for (final m in store.meds) {
        final slots = m.times.map(slotLabel).join(', ');
        final taken = m.times
            .where((s) => m.takenToday[s] == true)
            .map(slotLabel)
            .toList();
        b.writeln(
          '- ${m.name} ${m.dosage} at $slots'
          "${taken.isEmpty ? '' : ' [already taken: ${taken.join(', ')}]'}",
        );
      }
    }
    if (store.vitals.isNotEmpty) {
      b.writeln('Recent readings:');
      for (final v in store.vitals.take(6)) {
        b.writeln(
          '- ${v.type == 'bp' ? 'Blood pressure' : v.type == 'sugar' ? 'Blood sugar' : 'Heart rate'}: '
          '${v.type == 'bp' ? '${v.value1}/${v.value2}' : v.value1} '
          '(${DateFormat('MMM d').format(v.at)}) — ${assessVital(v).label}',
        );
      }
    }
    b.writeln(
      'Rules: You are a kind health companion inside a medicine reminder app. '
      'Use short, simple sentences for an older adult. You may explain general '
      'health information, but never diagnose, never suggest changing doses, '
      'and always remind the user to ask their doctor or pharmacist about '
      'medicines. If the question sounds urgent (chest pain, trouble '
      'breathing, fainting, stroke signs), tell them to call emergency '
      'services right away. Write plain text only: no markdown, no asterisks, '
      'no bullet symbols other than simple dashes. Keep replies under 150 '
      'words.',
    );
    return b.toString();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _waiting) return;
    FocusManager.instance.primaryFocus?.unfocus();
    _controller.clear();
    setState(() {
      _messages.add(_ChatMsg(true, text));
      _waiting = true;
    });
    _scrollDown();

    final key = AiStore.instance.apiKey.trim();
    if (key.isEmpty) {
      setState(() {
        _messages.add(
          _ChatMsg(
            false,
            t(
              'Add your free Google AI key in Settings → Health assistant first.',
              'පළමුව Settings → Health assistant හි නොමිලේ Google AI යතුර එක්කරන්න.',
              'முதலில் Settings → Health assistant இல் இலவச Google AI விசையைச் சேர்க்கவும்.',
            ),
          ),
        );
        _waiting = false;
      });
      return;
    }

    try {
      final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/'
        'gemini-3.8-flash:generateContent?key=$key',
      );
      final history = _messages.length > 13
          ? _messages.sublist(_messages.length - 13)
          : _messages;
      final res = await postChat(
        url,
        jsonEncode({
          'systemInstruction': {
            'parts': [{'text': _buildContext()}],
          },
          'contents': [
            for (final m in history)
              {
                'role': m.fromUser ? 'user' : 'model',
                'parts': [
                  {'text': m.text},
                ],
              },
          ],
          'generationConfig': {'temperature': 0.4, 'maxOutputTokens': 900},
        }),
      );
      String reply;
      if (res.statusCode == 200) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final parts =
            ((json['candidates'] as List?)?.firstOrNull
                    as Map<String, dynamic>?)?['content']
                as Map<String, dynamic>?;
        reply =
            (((parts?['parts'] as List?)?.firstOrNull
                        as Map<String, dynamic>?)?['text'] as String? ??
                    '')
                .trim();
        if (reply.isEmpty) reply = t('Empty reply — try again.', 'හිස් පිළිතුර — නැවත උත්සාහ කරන්න.', 'வெற்று பதில் — மீண்டும் முயற்சிக்கவும்.');
      } else if (res.statusCode == 400 || res.statusCode == 403) {
        reply = t(
          'That key was not accepted. Check it in Settings → Health assistant.',
          'යතුර පිළිගත් නැත. Settings → Health assistant හි පරීක්ෂා කරන්න.',
          'விசை ஏற்றுக்கொள்ளப்படவில்லை. Settings → Health assistant இல் சரிபார்க்கவும்.',
        );
      } else if (res.statusCode == 429) {
        reply = t(
          'Too many requests — wait a minute and try again.',
          'ඉතා වේගවත් ඉල්ලීම් — මොහොතක් රැඳී නැවත උත්සාහ කරන්න.',
          'மிக அதிக கோரிக்கைகள் — ஒரு நிமிடம் கழித்து முயற்சிக்கவும்.',
        );
      } else {
        reply = t(
          'Could not reach the assistant (${res.statusCode}). Try again later.',
          'උදවියට සම්බන්ධ විය නොහැක (${res.statusCode}). පසුව නැවත උත්සාහ කරන්න.',
          'உதவியாளரை அணுக முடியவில்லை (${res.statusCode}). பின்னர் முயற்சிக்கவும்.',
        );
      }
      setState(() {
        _messages.add(_ChatMsg(false, _cleanMarkdown(reply)));
        _waiting = false;
      });
      _scrollDown();
    } catch (_) {
      setState(() {
        _messages.add(
          _ChatMsg(
            false,
            t(
              'No internet connection. Try again when online.',
              'අන්තර්ජාල සම්බන්ධතාවක් නැත. අනුබද්ධ වූ පසු නැවත උත්සාහ කරන්න.',
              'இணைய இணைப்பு இல்லை. பின்னர் முயற்சிக்கவும்.',
            ),
          ),
        );
        _waiting = false;
      });
    }
  }

  /// Models sometimes emit markdown bold/italics; show plain text instead.
  static String _cleanMarkdown(String s) {
    return s.replaceAll('**', '').replaceAll('*', '').replaceAll('###', '').trim();
  }

  static Future<http.Response> postChat(Uri url, String body) async {
    return http.post(
      url,
      headers: {'content-type': 'application/json'},
      body: body,
    );
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = [
      t('What medicines do I take today?', 'අද මම ඖෂධ මොනවාද ගන්නේ?', 'இன்று நான் என்ன மருந்துகள் எடுக்க வேண்டும்?'),
      t('Is my blood pressure okay?', 'මගේ රුධිර පීඩනය හරිද?', 'என் இரத்த அழுத்தம் சரியானதா?'),
      t('What should I eat for strong bones?', 'ශක්තිමත් අස්ථි සඳහා මම මොනවා කමිද?', 'வலுவான எலும்புகளுக்கு என்ன சாப்பிட வேண்டும்?'),
    ];
    return BigPage(
      title: t('Health Assistant', 'සෞඛ්‍ය සහායක', 'சுகாதார உதவியாளர்'),
      color: kInfo,
      showBack: widget.showBack,
      speech: null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
            child: Text(
              t(
                'Friendly advice, not a doctor. For urgent problems, call for help.',
                'මිතුරු උපදෙස්, වෛද්‍යවරයෙකු නොවේ. හදිසි ගැටලු සඳහා හදිසි උදව් අමතන්න.',
                'நண்பர் அறிவுரை, மருத்துவர் அல்ல. அவசரமான பிரச்சினைகளுக்கு அவசர உதவி அழைக்கவும்.',
                'Nasihat mesra, bukan doktor. Untuk kecemasan, panggil bantuan.',
              ),
              style: TextStyle(fontSize: 14, color: kTextDim),
            ),
          ),
          Expanded(
            child: _messages.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const SizedBox(height: 40),
                      Icon(Icons.chat_rounded, size: 60, color: kTextDim),
                      const SizedBox(height: 14),
                      Center(
                        child: Text(
                          t('Ask me anything about your health.', 'ඔබේ සෞඛ්‍යය ගැන ඕනෑම දෙයක් අහන්න.', 'உங்கள் சுகாதாரம் பற்றி எதையும் கேளுங்கள்.'),
                          style: TextStyle(fontSize: 18, color: kTextDim),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 22),
                      for (final s in suggestions) ...[
                        Center(
                          child: OutlinedButton(
                            onPressed: () {
                              _controller.text = s;
                              _send();
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: kBorder, width: 1.5),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                            ),
                            child: Text(s, style: TextStyle(fontSize: 17, color: kText)),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(20),
                    itemCount: _messages.length + (_waiting ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (i == _messages.length) {
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: CircularProgressIndicator(color: kInfo),
                          ),
                        );
                      }
                      final m = _messages[i];
                      return Align(
                        alignment: m.fromUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.widthOf(context) * 0.82,
                          ),
                          decoration: BoxDecoration(
                            color: m.fromUser ? kInfo : kCardSoft,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: kBorder, width: 1.2),
                          ),
                          child: Text(
                            m.text,
                            style: TextStyle(
                              fontSize: 17,
                              color: m.fromUser ? kOnAccent : kText,
                              height: 1.35,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      style: TextStyle(fontSize: 18, color: kText),
                      decoration: InputDecoration(
                        hintText: t('Type your question…', 'ඔබේ ප්‍රශ්නය ලියන්න…', 'உங்கள் கேள்வியை எழுதுங்கள்…'),
                        hintStyle: TextStyle(fontSize: 16, color: kTextDim),
                        filled: true,
                        fillColor: kCardSoft,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: FilledButton(
                      onPressed: _send,
                      style: FilledButton.styleFrom(
                        backgroundColor: kInfo,
                        foregroundColor: kOnAccent,
                        shape: const CircleBorder(),
                        padding: EdgeInsets.zero,
                      ),
                      child: Icon(Icons.arrow_upward_rounded, size: 28),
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
}
