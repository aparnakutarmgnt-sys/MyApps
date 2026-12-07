import 'package:flutter_test/flutter_test.dart';
import 'package:nextbite/data/options.dart';
import 'package:nextbite/models.dart';

void main() {
  test('meal type is picked from the time of day', () {
    expect(mealForNow(DateTime(2026, 1, 1, 8)), 'Breakfast');
    expect(mealForNow(DateTime(2026, 1, 1, 13)), 'Lunch');
    expect(mealForNow(DateTime(2026, 1, 1, 23)), 'Midnight meal');
  });

  test('recipe JSON from Gemini parses loosely', () {
    final r = Recipe.fromJson({
      'name': 'Paneer Tikka',
      'minutes': '25 min',
      'calories': 320,
      'uses': ['Paneer', 'Curd / Yogurt'],
      'steps': ['Marinate', 'Grill'],
      'ingredients': [
        {'item': 'Paneer', 'quantity': '200 g'}
      ],
    });
    expect(r.minutes, 25);
    expect(r.hasDetail, isTrue);
    expect(r.ingredients.first.quantity, '200 g');
  });
}
