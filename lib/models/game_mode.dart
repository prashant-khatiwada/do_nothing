enum GameMode {
  stillness,
  breath,
  meditation,
}

enum StillnessStyle {
  handsOff,
  fingerHold,
}

extension StillnessStyleExtension on StillnessStyle {
  String get displayName {
    return switch (this) {
      StillnessStyle.handsOff => 'Hands Off',
      StillnessStyle.fingerHold => 'Finger Hold',
    };
  }

  String get description {
    return switch (this) {
      StillnessStyle.handsOff =>
        'Set your phone down. Don\'t move or touch the screen.',
      StillnessStyle.fingerHold =>
        'Rest one finger gently on the circle without lifting or sliding.',
    };
  }
}

extension GameModeExtension on GameMode {
  String get displayName {
    return switch (this) {
      GameMode.stillness => 'Stillness',
      GameMode.breath => 'Breath',
      GameMode.meditation => 'Meditation',
    };
  }

  String get subtitle {
    return switch (this) {
      GameMode.stillness => 'Stay still & quiet to collect Zen Points',
      GameMode.breath => 'Follow the slow inhale & exhale ring',
      GameMode.meditation => 'Close your eyes & listen to ambient sounds',
    };
  }
}
