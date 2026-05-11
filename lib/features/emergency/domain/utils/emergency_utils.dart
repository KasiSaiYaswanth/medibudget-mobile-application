class EmergencyUtils {
  static const Map<String, List<String>> firstAidTips = {
    "chest pain": [
      "Sit down and rest in a comfortable position",
      "Chew an aspirin (300mg) if not allergic",
      "Loosen any tight clothing",
      "Do NOT exert yourself physically",
    ],
    "breathing difficulty": [
      "Sit upright — do not lie flat",
      "Loosen tight clothing around chest and neck",
      "Try pursed-lip breathing: inhale through nose, exhale slowly through pursed lips",
      "If you have an inhaler, use it now",
    ],
    "stroke": [
      "Note the time symptoms started — critical for treatment",
      "Use FAST: Face drooping, Arm weakness, Speech difficulty, Time to call emergency",
      "Do NOT give food, water, or medication",
      "Keep the person still and comfortable",
    ],
    "unconsciousness": [
      "Check for breathing and pulse",
      "Place the person in recovery position (on their side)",
      "Do NOT put anything in their mouth",
      "Clear the area of any hazards",
    ],
    "default": [
      "Stay calm and call emergency services immediately",
      "Do not move unless in immediate danger",
      "If possible, have someone stay with you",
      "Keep airways clear and monitor breathing",
    ],
  };

  static List<String> getFirstAidTips(String symptom) {
    final s = symptom.toLowerCase();
    for (final key in firstAidTips.keys) {
      if (key != "default" && s.contains(key)) return firstAidTips[key]!;
    }
    return firstAidTips["default"]!;
  }

  static String? detectEmergencySymptom(String text) {
    final patterns = [
      {'regex': RegExp(r'severe\s+chest\s+pain|chest\s+pain.*severe|crushing.*chest', caseSensitive: false), 'label': "Severe Chest Pain"},
      {'regex': RegExp(r'breathing\s+difficult|difficulty\s+breathing|can\x27?t\s+breathe|shortness\s+of\s+breath|breathless', caseSensitive: false), 'label': "Breathing Difficulty"},
      {'regex': RegExp(r'unconscious|loss\s+of\s+consciousness|faint(ed|ing)|passed?\s+out|unresponsive', caseSensitive: false), 'label': "Unconsciousness"},
      {'regex': RegExp(r'stroke|face\s+droop|slurred?\s+speech|sudden\s+numbness|paralysis', caseSensitive: false), 'label': "Stroke Indicators"},
      {'regex': RegExp(r'severe\s+(bleeding|hemorrhag|haemorrhag)|heavy\s+bleeding|blood\s+loss', caseSensitive: false), 'label': "Severe Bleeding"},
      {'regex': RegExp(r'heart\s+attack|cardiac\s+arrest', caseSensitive: false), 'label': "Heart Attack"},
      {'regex': RegExp(r'seizure|convulsion|epileptic', caseSensitive: false), 'label': "Seizure"},
      {'regex': RegExp(r'anaphyla|severe\s+allergic|throat\s+swell', caseSensitive: false), 'label': "Severe Allergic Reaction"},
      {'regex': RegExp(r'severe\s+burn|third\s+degree\s+burn', caseSensitive: false), 'label': "Severe Burns"},
      {'regex': RegExp(r'suicid|self[- ]harm|want\s+to\s+die', caseSensitive: false), 'label': "Mental Health Emergency"},
    ];

    for (final pattern in patterns) {
      if ((pattern['regex'] as RegExp).hasMatch(text)) return pattern['label'] as String;
    }
    return null;
  }
}
