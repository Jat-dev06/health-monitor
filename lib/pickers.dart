import 'package:flutter/material.dart';

import 'l10n.dart';
import 'notifications.dart';
import 'store.dart';
import 'ui.dart';
import 'widget_bridge.dart';

// Language & text-size pickers shared by the Settings screen and the home header.

void pickTextSize(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text(
        t('Text size', 'අකුරු ප්‍රමාණය', 'எழுத்து அளவு'),
        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
      ),
      children: [
        for (final (scale, label) in [
          (1.0, t('Standard', 'සාමාන්‍ය', 'சாதாரணம்')),
          (1.125, t('Large', 'ලොකු', 'பெரிது')),
          (1.25, t('Extra large', 'බොහෝ ලොකු', 'மிகப் பெரிது')),
          (1.4, t('Maximum', 'උපරිම', 'அதிகபட்சம்')),
        ])
          SimpleDialogOption(
            onPressed: () {
              Languages.instance.setTextScale(scale);
              Store.instance.textScale = scale;
              Store.instance.saveTextScale();
              Navigator.pop(ctx);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 36,
                    child: Languages.instance.textScale == scale
                        ? Icon(Icons.check_circle, color: kPrimary, size: 30)
                        : null,
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 25 * scale,
                      fontWeight: FontWeight.w600,
                      color: Languages.instance.textScale == scale
                          ? kPrimary
                          : kText,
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

void pickLanguage(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text(
        t('Language', 'භාෂාව', 'மொழி'),
        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
      ),
      children: [
        for (final (code, label) in [
          ('en', 'English'),
          ('ms', 'Bahasa Melayu'),
          ('si', 'සිංහල'),
          ('ta', 'தமிழ்'),
        ])
          SimpleDialogOption(
            onPressed: () {
              Languages.instance.set(code);
              Store.instance.lang = code;
              Store.instance.saveLang();
              Notifications.instance.rescheduleAll();
              Notifications.instance.rescheduleAppointmentReminders();
              WidgetBridge.pushNextDose();
              Navigator.pop(ctx);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 36,
                    child: Languages.instance.code == code
                        ? Icon(Icons.check_circle, color: kPrimary, size: 30)
                        : null,
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w600,
                      color: Languages.instance.code == code
                          ? kPrimary
                          : kText,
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
