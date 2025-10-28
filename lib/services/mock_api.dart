import 'dart:math';

class MockApi {
  final Random _rnd = Random();

  /// Simulates generation: 2-3s delay, ~50% chance to throw, otherwise returns an image URL
  Future<String> generate(String prompt) async {
    final delayMs = 2000 + _rnd.nextInt(1000); // 2000-2999 ms
    await Future.delayed(Duration(milliseconds: delayMs));

    final fail = _rnd.nextBool(); // ~50% fail
    if (fail) {
      throw Exception('Generation failed. Please try again.');
    }

    // Prefer returning a local asset to avoid network flakes. Occasionally return a network image for variety.
    final pick = _rnd.nextInt(3); // 0..2
    if (pick == 0) {
      final seed = prompt.hashCode.abs() % 1000;
      return 'https://picsum.photos/seed/$seed/800/600';
    }

    // Local asset path (ResultScreen treats strings starting with "asset:" specially)
    return 'asset:assets/placeholder.png';
  }
}
