class DogMotivation {
  // Map of specific numbers to messages
  static final Map<int, List<String>> _messages = {
    0: ["First paw step! You can do it!", "Swipe your first dog!"],
    1: [
      "First paw step! Keep it up!",
      "You're off to a great start!",
      "One small tail wag at a time!",
      "A good start deserves a scratch behind the ears!",
    ],
    2: [
      "Two paws forward! Well done!",
      "Double the fun! Keep going!",
      "You’re building momentum!",
      "Keep chasing that ball of progress!",
    ],
    5: [
      "High five! You’re doing fantastic!",
      "Five paws up for you!",
      "You're really on a streak!",
      "Tail wags all around!",
    ],
    10: [
      "Nice! Keep on going!",
      "Ten treats earned! Excellent work!",
      "Your streak is pawsome!",
      "You’re really making waves!",
      "Keep chasing that tail of success!",
    ],
    20: [
      "Twenty! You're on fire!",
      "Pawsome streak! Keep it up!",
      "So many tail wags for you!",
      "You're a top dog in motivation!",
    ],
    50: [
      "Half a century! Incredible!",
      "Pawsitively amazing!",
      "Tail wagging excellence!",
      "You’re dominating this challenge!",
    ],
    100: [
      "Centurion of success!",
      "100 tail wags to you!",
      "You are legendary!",
      "Keep shining, top dog!",
    ],
  };

  // Default messages if needed
  static final List<String> _defaultMessages = [
    "Keep going, you’re doing great!",
    "Paws up! Keep it up!",
    "You’re on a streak, don’t stop now!",
    "Tail wags all the way!",
  ];

  /// Finds the closest key
  static int closestNumber(int number) {
    int closest = _messages.keys.first;
    int minDiff = (number - closest).abs();

    for (int key in _messages.keys) {
      int diff = (number - key).abs();
      if (diff < minDiff) {
        closest = key;
        minDiff = diff;
      }
    }

    return closest;
  }

  /// Returns a random motivational message
  static String getMessage(int number) {
    int closest = closestNumber(number);

    final list = _messages[closest] ?? _defaultMessages;
    list.shuffle();
    return list.first;
  }
}
