import 'package:flutter_test/flutter_test.dart';

// Assuming parse logic logic is extracted, but if it is inside the widget/controller
// we can simulate it here to ensure the logic we *intend* to use is correct.

List<String> splitIngredients(String input) {
  return input.split('\n').where((s) => s.trim().isNotEmpty).toList();
}

void main() {
  group('Quick Add Parsing', () {
    test('Splits lines correctly', () {
      const input = "1 cup flour\n2 eggs\n\n1 tsp vanilla";
      final result = splitIngredients(input);
      expect(result.length, 3);
      expect(result[0], "1 cup flour");
      expect(result[1], "2 eggs");
      expect(result[2], "1 tsp vanilla");
    });
  });
}
