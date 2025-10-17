import 'package:flutter/material.dart';
import 'sudoku_setup_screen.dart';

class SudokuGameScreen extends StatefulWidget {
  const SudokuGameScreen({super.key});

  @override
  State<SudokuGameScreen> createState() => _SudokuGameScreenState();
}

class _SudokuGameScreenState extends State<SudokuGameScreen> {
  @override
  Widget build(BuildContext context) {
    // Redirect to setup screen
    return const SudokuSetupScreen();
  }
}
