import 'package:flutter/material.dart';

class WorkoutIcons {
  WorkoutIcons._();

  static const Map<String, IconData> icons = {
    'bolt': Icons.bolt_rounded,
    'fitness_center': Icons.fitness_center_rounded,
    'directions_run': Icons.directions_run_rounded,
    'local_fire_department': Icons.local_fire_department_rounded,
    'accessibility_new': Icons.accessibility_new_rounded,
    'calendar_today': Icons.calendar_today_rounded,
  };

  static IconData getIcon(String name) {
    return icons[name] ?? Icons.fitness_center_rounded;
  }
}
