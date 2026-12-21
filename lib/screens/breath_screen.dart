import 'package:flutter/material.dart';
import 'package:do_nothing/models/game_mode.dart';
import 'package:do_nothing/screens/session_screen.dart';

class BreathScreen extends StatelessWidget {
  const BreathScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SessionScreen(mode: GameMode.breath);
  }
}
