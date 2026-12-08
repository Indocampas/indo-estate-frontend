final RegExp _anyLetter = RegExp(r'\p{L}', unicode: true);
final RegExp _latinLetter = RegExp(r'[A-Za-z]');
final RegExp _sentenceEnd = RegExp(r'[.!?\u0964\u06D4]\s');

bool isMostlyLatin(String text) {
  final letters = _anyLetter.allMatches(text).length;
  if (letters == 0) return true;
  final latin = _latinLetter.allMatches(text).length;
  return latin / letters >= 0.8;
}

String prepareForSpeech(String text) {
  final lines = text
      .replaceAll('\u20B9', ' rupees ')
      .replaceAll(RegExp(r'[*#_`]'), '')
      .split('\n')
      .map((l) => l.trim().replaceFirst(RegExp(r'^[-\u2022]\s+'), ''))
      .where((l) => l.isNotEmpty);
  final out = StringBuffer();
  for (final line in lines) {
    if (out.isNotEmpty) out.write(' ');
    out.write(line);
    if (!RegExp(r'[.!?\u0964\u06D4:]$').hasMatch(line)) out.write('.');
  }
  return out.toString().replaceAll(RegExp(r'[ \t]+'), ' ').trim();
}

List<String> splitForSpeech(String text, {int maxChars = 3000}) {
  final clean = text.trim();
  if (clean.isEmpty) return const [];
  if (clean.length <= maxChars) return [clean];

  final chunks = <String>[];
  var rest = clean;
  while (rest.length > maxChars) {
    var cut = -1;
    for (final m in _sentenceEnd.allMatches(rest.substring(0, maxChars))) {
      cut = m.end;
    }
    if (cut <= 0) cut = rest.lastIndexOf(' ', maxChars);
    if (cut <= 0) cut = maxChars;
    chunks.add(rest.substring(0, cut).trim());
    rest = rest.substring(cut).trim();
  }
  if (rest.isNotEmpty) chunks.add(rest);
  return chunks;
}

String aiSpeechErrorMessage(String code, String languageName) {
  switch (code) {
    case 'error_permission':
      return 'Microphone access is turned off. Allow microphone and speech '
          'recognition for Indo Estate in your phone settings, then try again.';
    case 'error_no_match':
    case 'error_speech_timeout':
      return "I didn't catch that. Tap the microphone and try again.";
    case 'error_network':
    case 'error_network_timeout':
    case 'error_server':
    case 'error_server_disconnected':
      return 'Voice input needs an internet connection for this language. '
          'Check your connection and try again.';
    case 'error_language_not_supported':
    case 'error_language_unavailable':
      return '$languageName voice input is not available on this device. '
          'You can type your message instead, or change the assistant language.';
    case 'error_audio':
    case 'error_busy':
    case 'error_client':
      return 'The microphone is busy or unavailable. Close other apps that '
          'use it and try again.';
    case 'unavailable':
      return 'Speech recognition is not available on this device, or it is '
          'turned off in your phone settings.';
    default:
      return 'Voice input stopped unexpectedly. Please try again.';
  }
}
