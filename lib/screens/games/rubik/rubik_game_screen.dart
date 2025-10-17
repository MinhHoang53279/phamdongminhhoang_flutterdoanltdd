import 'package:flutter/material.dart';
import 'rubik_setup_screen.dart';

class RubikGameScreen extends StatefulWidget {
  const RubikGameScreen({super.key});

  @override
  State<RubikGameScreen> createState() => _RubikGameScreenState();
}

class _RubikGameScreenState extends State<RubikGameScreen> {
  @override
  Widget build(BuildContext context) {
    // Redirect to setup screen
    return const RubikSetupScreen();
  }
}
