import 'package:flutter/material.dart';
import 'package:do_nothing/models/game_mode.dart';
import 'package:do_nothing/screens/session_screen.dart';

class StillnessScreen extends StatelessWidget {
  const StillnessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SessionScreen(mode: GameMode.stillness);
  }
}
