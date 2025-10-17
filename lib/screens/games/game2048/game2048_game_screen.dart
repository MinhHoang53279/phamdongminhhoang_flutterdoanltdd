import 'package:flutter/material.dart';
import 'game2048_setup_screen.dart';

class Game2048GameScreen extends StatefulWidget {
  const Game2048GameScreen({super.key});

  @override
  State<Game2048GameScreen> createState() => _Game2048GameScreenState();
}

class _Game2048GameScreenState extends State<Game2048GameScreen> {
  @override
  Widget build(BuildContext context) {
    // Redirect to setup screen
    return const Game2048SetupScreen();
  }
}
