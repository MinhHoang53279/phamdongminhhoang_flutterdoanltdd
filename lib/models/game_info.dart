import 'package:flutter/material.dart';

class GameInfo {
  final String title;
  final String description;
  final IconData icon;
  final LinearGradient gradient;
  final Widget route;

  const GameInfo({
    required this.title,
    required this.description,
    required this.icon,
    required this.gradient,
    required this.route,
  });
}
