import '../../../core/domain/item_type.dart';

/// Local heuristic classifier — stand-in for the FastAPI NL pipeline (PRD Ch.21.4).
/// Rules are intentionally simple and overridable by the user on save.
ItemType classifyInput(String raw) {
  final text = raw.trim().toLowerCase();
  if (text.isEmpty) return ItemType.note;

  if (_matchesAny(text, const [
    r'\b(meeting|call with|appointment|interview|lunch with|dinner with)\b',
    r'\bat\s+\d{1,2}(:\d{2})?\s*(am|pm)?\b',
    r'\b\d{1,2}(:\d{2})?\s*(am|pm)\b',
  ])) {
    return ItemType.event;
  }

  if (_matchesAny(text, const [
    r'\b(remind me|reminder|dont forget|do not forget)\b',
    r"\bdon't forget\b",
    r'\b(tomorrow|tonight|next week|every (day|monday|tuesday|wednesday|thursday|friday))\b',
  ]) &&
      !_looksLikeTaskVerb(text)) {
    return ItemType.reminder;
  }

  if (_looksLikeTaskVerb(text) ||
      _matchesAny(text, const [
        r'\b(todo|to-do|to do|finish|complete|buy|send|submit|pay|book)\b',
      ])) {
    return ItemType.task;
  }

  if (_matchesAny(text, const [
    r'\b(remind|reminder)\b',
  ])) {
    return ItemType.reminder;
  }

  return ItemType.note;
}

bool _looksLikeTaskVerb(String text) {
  return RegExp(
    r'^(call|email|text|message|write|fix|update|review|read|clean|wash|pack|schedule|cancel)\b',
  ).hasMatch(text);
}

bool _matchesAny(String text, List<String> patterns) {
  for (final pattern in patterns) {
    if (RegExp(pattern).hasMatch(text)) return true;
  }
  return false;
}
