/// Curated reflection prompt bank — one per day, rotating (PRD Ch.21.13).
const reflectionPrompts = [
  "What's one thing that went well today?",
  'What are you grateful for right now?',
  'What did you learn today, big or small?',
  'What would make tomorrow feel a little easier?',
  'Who made your day better, even in a small way?',
  'What progress are you quietly proud of?',
  'What moment today would you like to remember?',
];

String reflectionPromptForDate(DateTime date) {
  final dayOfYear = date.difference(DateTime(date.year)).inDays;
  return reflectionPrompts[dayOfYear % reflectionPrompts.length];
}
