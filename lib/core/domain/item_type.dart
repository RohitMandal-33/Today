import 'package:flutter/material.dart';

/// Item kinds resolved by NL parsing (PRD Ch.14).
enum ItemType {
  task,
  event,
  note,
  reminder;

  String get storageValue => name;

  String get label => switch (this) {
        ItemType.task => 'Task',
        ItemType.event => 'Event',
        ItemType.note => 'Note',
        ItemType.reminder => 'Reminder',
      };

  IconData get icon => switch (this) {
        ItemType.task => Icons.check_circle_outline,
        ItemType.event => Icons.event_outlined,
        ItemType.note => Icons.note_outlined,
        ItemType.reminder => Icons.notifications_outlined,
      };

  static ItemType fromStorage(String value) {
    return ItemType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => ItemType.note,
    );
  }
}
