import 'package:flutter/material.dart';

/// Very small hand-rolled i18n: English / Sinhala / Tamil / Malay.
/// Sinhala & Tamil are inline at every call site; Malay uses the
/// dictionary below (keyed by the English text; '#' matches any number).

class Languages extends ChangeNotifier {
  static final Languages instance = Languages._();
  Languages._();

  String code = 'en'; // 'en' | 'si' | 'ta' | 'ms'
  double textScale = 1.0; // 1.0 | 1.15 | 1.3

  void set(String code) {
    this.code = code;
    notifyListeners();
  }

  void setTextScale(double scale) {
    textScale = scale;
    notifyListeners();
  }

  String get name => t('Language', 'භාෂාව', 'மொழி');
}

final t = _t;
String _t(String en, String si, String ta, [String? ms]) {
  switch (Languages.instance.code) {
    case 'si':
      return si;
    case 'ta':
      return ta;
    case 'ms':
      return ms ?? _ms[en] ?? _ms[_normalize(en)] ?? en;
    default:
      return en;
  }
}

String _normalize(String s) => s.replaceAll(RegExp(r'\d+'), '#');

// ---------- Bahasa Melayu ----------
// Keys are either the exact English string or the digit-normalized pattern.

const _ms = <String, String>{
  // Greeting / home
  'Good morning': 'Selamat pagi',
  'Good afternoon': 'Selamat tengah hari',
  'Good evening': 'Selamat petang',
  'My Health': 'Kesihatan Saya',
  'My Medicines': 'Ubat Saya',
  'Take my pills': 'Ambil ubat saya',
  'My Numbers': 'Angka Saya',
  'Blood pressure, sugar, heart': 'Tekanan darah, gula, jantung',
  'My Appointments': 'Temu janji Saya',
  'Doctor visits': 'Lawatan doktor',
  'Get Help': 'Dapatkan Bantuan',
  'Call for help fast': 'Dapatkan bantuan dengan cepat',
  '1 medicine to take now': '1 ubat untuk diambil sekarang',
  '# medicines to take now': '# ubat untuk diambil sekarang',
  '1 earlier dose not checked off': '1 dos awal tidak ditandakan',
  '# earlier doses not checked off': '# dos awal tidak ditandakan',
  '+ # from earlier today': '+ # daripada awal hari ini',
  '# of # taken today': '# daripada # diambil hari ini',
  '# of # doses taken today': '# daripada # dos diambil hari ini',
  '# of # doses taken today.': '# daripada # dos diambil hari ini.',
  '# of # doses taken this week': '# daripada # dos diambil minggu ini',
  '# of # doses taken this week.': '# daripada # dos diambil minggu ini.',
  'All medicines taken — well done!': 'Semua ubat telah diambil — bagus!',
  'All done — well done!': 'Semua selesai — bagus!',
  'Medicines today: # of # taken': 'Ubat hari ini: # daripada # diambil',
  'Send weekly summary to family': 'Hantar ringkasan mingguan ke keluarga',
  'Weekly health summary': 'Ringkasan kesihatan mingguan',
  '#\u0027s weekly health summary': 'Ringkasan kesihatan mingguan #',
  'Medicines: # of # doses (#%)': 'Ubat: # daripada # dos (#%)',
  'Medicines': 'Ubat',
  'Next appointment: #': 'Temu janji seterusnya: #',
  'Missed today: #': 'Tertinggal hari ini: #',

  // Slots & time
  'Morning': 'Pagi',
  'Noon': 'Tengah hari',
  'Evening': 'Petang',
  'Night': 'Malam',
  'Today': 'Hari ini',
  'Tomorrow': 'Esok',
  'Yesterday': 'Semalam',
  'In # days': 'Dalam # hari',
  'Reminder times': 'Masa peringatan',
  'Pick the hour for each daily reminder.': 'Pilih jam untuk setiap peringatan harian.',
  'Save times': 'Simpan masa',
  'This week': 'Minggu ini',
  'No doses scheduled yet': 'Tiada dos dijadualkan',
  'No doses scheduled yet.': 'Tiada dos dijadualkan lagi.',
  'No medicines': 'Tiada ubat',

  // Generic
  'Back': 'Kembali',
  'OK': 'OK',
  'Cancel': 'Batal',
  'Delete': 'Padam',
  'Almost there': 'Hampir siap',
  'Settings': 'Tetapan',
  'Language': 'Bahasa',
  'Text size': 'Saiz tulisan',
  'Normal': 'Normal',
  'Large': 'Besar',
  'Extra large': 'Sangat besar',
  'Share': 'Kongsi',

  // Medicines
  'No medicines yet': 'Tiada ubat lagi',
  'Ask a family member to add\nyour medicines here.': 'Minta ahli keluarga menambah\nubat anda di sini.',
  'Add a medicine': 'Tambah ubat',
  'New medicine': 'Ubat baharu',
  'Edit medicine': 'Sunting ubat',
  'Medicine name': 'Nama ubat',
  'How much? (e.g. 1 pill)': 'Berapa banyak? (cth: 1 biji)',
  'Instructions (optional)': 'Arahan (pilihan)',
  'After food': 'Selepas makan',
  'Before food': 'Sebelum makan',
  'With water': 'Dengan air',
  'Pills in bottle (optional)': 'Jumlah pil dalam botol (pilihan)',
  'When to take it?': 'Bila ambil?',
  'Save medicine': 'Simpan ubat',
  'Delete medicine': 'Padam ubat',
  'This removes the medicine and its daily reminders.': 'Ini membuang ubat dan peringatan harianya.',
  'Please write the medicine name and pick at least one time of day.': 'Sila tulis nama ubat dan pilih sekurang-kurangnya satu masa.',
  'As directed': 'Seperti diarahkan',
  '# pills left': '# biji pil lagi',
  'Only # left — refill soon': 'Tinggal # sahaja — isi semula segera',
  'Out of pills — refill now': 'Habis pil — isi semula sekarang',
  'Loud alarm': 'Penggera kuat',
  'Rings loudly until stopped — for medicines that must never be missed.': 'Berbunyi kuat sehingga dihentikan — untuk ubat yang tidak boleh terlepas.',

  // Vitals
  'Blood Pressure': 'Tekanan Darah',
  'Blood pressure': 'Tekanan darah',
  'Two numbers, like 120 over 80': 'Dua nombor, cth 120 atas 80',
  'Blood Sugar': 'Gula Darah',
  'Blood sugar': 'Gula darah',
  'One number, like 100': 'Satu nombor, cth 100',
  'Heart Rate': 'Degupan Jantung',
  'Heart rate': 'Degupan jantung',
  'Beats per minute': 'Degupan per minit',
  'Top number (systolic)': 'Nombor atas (sistolik)',
  'Bottom number (diastolic)': 'Nombor bawah (diastolik)',
  'Save this reading': 'Simpan bacaan ini',
  'Saved!': 'Disimpan!',
  'Your reading was saved.': 'Bacaan anda disimpan.',
  'Recent readings': 'Bacaan terkini',
  'Nothing recorded yet.\nPick one of the buttons above.': 'Tiada rekod lagi.\nPilih salah satu butang di atas.',
  'Send to family': 'Hantar ke keluarga',
  'My recent health summary:': 'Ringkasan kesihatan terkini saya:',
  'BP': 'TD',
  'Sugar': 'Gula',
  'Heart': 'Jantung',
  'All': 'Semua',
  'Low': 'Rendah',
  'Slightly high': 'Sedikit tinggi',
  'Fast': 'Laju',
  'High — check with doctor': 'Tinggi — jumpa doktor',
  'After meal': 'Selepas makan',
  'Before meal': 'Sebelum makan',
  'Resting': 'Berehat',
  'After walking': 'Selepas berjalan',
  'Delete this reading?': 'Padam bacaan ini?',
  'over': 'atas',
  'No readings in this category yet.': 'Tiada bacaan dalam kategori ini.',
  'Range labels are a general guide only.': 'Label julat hanya panduan umum.',

  // Appointments
  'No appointments yet': 'Tiada temu janji lagi',
  'Add doctor visits here so you\nnever forget one.': 'Tambah lawatan doktor di sini\nsupaya tidak terlupa.',
  'Add an appointment': 'Tambah temu janji',
  'Doctor visit': 'Lawatan doktor',
  'Doctor name': 'Nama doktor',
  'Where? (clinic, hospital)': 'Di mana? (klinik, hospital)',
  'What to bring? (optional)': 'Apa yang dibawa? (pilihan)',
  'Save visit': 'Simpan lawatan',
  'Edit visit': 'Sunting lawatan',
  'Delete this visit': 'Padam lawatan ini',
  'Delete this visit?': 'Padam lawatan ini?',
  'Edit': 'Sunting',
  'Past visits': 'Lawatan lampau',
  'No upcoming appointments.': 'Tiada temu janji akan datang.',
  'You have # upcoming appointments.': 'Anda ada # temu janji akan datang.',
  'My upcoming doctor visits:': 'Lawatan doktor saya yang akan datang:',
  'Please write the doctor name.': 'Sila tulis nama doktor.',

  // Emergency / health card
  'CALL FOR HELP': 'PANGGIL BANTUAN',
  'CALL': 'PANGGIL',
  'Not now': 'Tidak sekarang',
  'In a real emergency:': 'Dalam kecemasan sebenar:',
  '#.  Stay calm.\n#.  Press the big red button.\n#.  If nobody answers, call #.': '#.  Bertenang.\n#.  Tekan butang merah besar.\n#.  Jika tiada jawapan, panggil #.',
  'My helper': 'Penolong saya',
  'No helper saved yet': 'Tiada penolong disimpan',
  'No helper saved yet.': 'Tiada penolong disimpan.',
  'Change helper': 'Tukar penolong',
  'Save my helper': 'Simpan penolong saya',
  'Helper': 'Penolong',
  'Helper name': 'Nama penolong',
  'Helper phone number': 'Nombor telefon penolong',
  'Save helper': 'Simpan penolong',
  'Please write a name and a phone number.': 'Sila tulis nama dan nombor telefon.',
  'My Health Card': 'Kad Kesihatan Saya',
  'My Health Card (optional)': 'Kad Kesihatan Saya (pilihan)',
  'Blood type': 'Kumpulan darah',
  'Allergies': 'Alergi',
  'Allergies (optional)': 'Alergi (pilihan)',
  'Allergies (e.g. Penicillin, none)': 'Alergi (cth Penisilin, tiada)',
  'Medical conditions (optional)': 'Penyakit (pilihan)',
  'Medical conditions (e.g. Diabetes)': 'Penyakit (cth Kencing manis)',
  'Diabetes': 'Kencing manis',
  'High BP': 'Tekanan darah tinggi',
  'None': 'Tiada',
  'Not sure': 'Tidak pasti',
  'Save health card': 'Simpan kad kesihatan',
  'Edit info': 'Sunting info',
  'Save blood type, allergies, or conditions to show a doctor or paramedic.': 'Simpan kumpulan darah, alergi atau penyakit untuk ditunjukkan kepada doktor.',
  'Helpful for doctors or in an emergency.': 'Membantu doktor atau dalam kecemasan.',
  'Call #': 'Panggil #',
  'Call emergency (#)?': 'Panggil kecemasan (#)?',

  // Backup / settings
  'Save or move your data': 'Simpan atau pindahkan data anda',
  'Medicines, readings, appointments\nand history are saved in one file.': 'Ubat, bacaan, temu janji\ndan sejarah disimpan dalam satu fail.',
  'Save backup file': 'Simpan fail sandaran',
  'Restore from backup': 'Pulihkan daripada sandaran',
  'Backup ready': 'Sandaran sedia',
  'Send it to yourself on WhatsApp or save to Files. On a new phone, use "Restore from backup".': 'Hantar kepada diri anda di WhatsApp atau simpan ke Fail. Di telefon baharu, gunakan "Pulihkan daripada sandaran".',
  'Restored!': 'Dipulihkan!',
  'Your data is back. Everything is up to date.': 'Data anda kembali. Semuanya dikemas kini.',
  'Could not restore': 'Tidak dapat memulihkan',
  'That file is not a My Health backup.': 'Fail itu bukan sandaran My Health.',

  // Setup
  'Welcome to My Health': 'Selamat datang ke Kesihatan Saya',
  'Step # of 3': 'Langkah # daripada 3',
  'Choose your language': 'Pilih bahasa anda',
  'What should we call you? (optional)': 'Apa panggilan anda? (pilihan)',
  'Your name (optional)': 'Nama anda (pilihan)',
  'Your name & helper': 'Nama anda & penolong',
  'Optional — you can change this anytime.': 'Pilihan — boleh diubah bila-bila masa.',
  'Skip': 'Langkau',
  'Next': 'Seterusnya',
  'Finish setup': 'Selesai persediaan',
  'Emergency number (e.g. 911 / 1990)': 'Nombor kecemasan (cth 999 / 1990)',
  'Who should "CALL FOR HELP" ring?': 'Siapa yang dihubungi "PANGGIL BANTUAN"?',
  'Preview: Take 1 pill in the morning': 'Pratonton: Ambil 1 pil pada waktu pagi',

  // Missed-dose follow-up
  'Did you take your pills?': 'Sudah ambil ubat?',

  // Trip mode
  'Trip mode': 'Mod perjalanan',
  'Pause all reminders — for travel or a hospital stay.': 'Hentikan semua peringatan — untuk perjalanan atau di hospital.',
  'Trip mode is on — reminders are paused.': 'Mod perjalanan aktif — peringatan dihentikan.',
  'Turn off': 'Matikan',
  'Trip mode — reminders paused.': 'Mod perjalanan — peringatan dihentikan.',

  // Speech fragments
  ' — taken': ' — diambil',
};
