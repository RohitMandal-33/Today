import 'package:flutter_test/flutter_test.dart';
import 'package:today_app/core/domain/item_type.dart';
import 'package:today_app/features/capture/domain/classify_input.dart';

void main() {
  group('classifyInput', () {
    test('detects tasks from action verbs', () {
      expect(classifyInput('Call mom'), ItemType.task);
      expect(classifyInput('Buy groceries'), ItemType.task);
      expect(classifyInput('Finish the report'), ItemType.task);
    });

    test('detects events from time / meeting cues', () {
      expect(classifyInput('Meeting with Alex at 3pm'), ItemType.event);
      expect(classifyInput('Lunch with Priya'), ItemType.event);
      expect(classifyInput('Interview at 10:30 am'), ItemType.event);
    });

    test('detects reminders', () {
      expect(classifyInput('Remind me to water plants'), ItemType.reminder);
      expect(classifyInput("Don't forget passport"), ItemType.reminder);
    });

    test('falls back to note', () {
      expect(classifyInput('Feeling focused today'), ItemType.note);
      expect(classifyInput(''), ItemType.note);
    });
  });
}
