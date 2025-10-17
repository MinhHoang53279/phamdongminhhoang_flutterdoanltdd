import 'package:flutter/material.dart';
import 'battleship_setup_screen.dart';

/// Entry point - Redirects to Setup Screen
class BattleshipScreen extends StatelessWidget {
  const BattleshipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Redirect to new complete Hasbro Battleship setup
    return const BattleshipSetupScreen();
  }
}
